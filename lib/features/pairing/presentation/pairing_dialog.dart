import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/l10n.dart';
import '../../devices/domain/device.dart';
import '../../devices/presentation/devices_controller.dart';
import 'code_form.dart';
import 'pairing_controller.dart';
import 'pairing_result.dart';
import 'qr_pane.dart';
import 'usb_pane.dart';

enum PairingMethod { qr, code, usb }

/// Resolves to the device the user chose to open after it connected, or null.
Future<Device?> showPairingDialog(
  BuildContext context,
  DevicesController devices,
  AppServices services,
) async {
  final device = await showDialog<Device>(
    context: context,
    builder: (context) => PairingDialog(devices: devices, services: services),
  );
  await devices.refresh();
  return device;
}

class PairingDialog extends StatefulWidget {
  const PairingDialog({
    super.key,
    required this.devices,
    required this.services,
  });

  final DevicesController devices;
  final AppServices services;

  @override
  State<PairingDialog> createState() => _PairingDialogState();
}

class _PairingDialogState extends State<PairingDialog> {
  late final PairingController _pairing;
  PairingMethod _method = PairingMethod.qr;

  @override
  void initState() {
    super.initState();
    _pairing = PairingController(widget.services.devices)..startQr();
  }

  @override
  void dispose() {
    _pairing.dispose();
    super.dispose();
  }

  /// Back to the method pages, to pair another device.
  void _pairAnother() {
    _pairing.reset();
    if (_method == PairingMethod.qr) {
      _pairing.startQr();
    }
  }

  void _choose(PairingMethod method) {
    setState(() => _method = method);
    if (method == PairingMethod.qr) {
      _pairing.startQr();
    } else {
      _pairing.stopQr();
    }
  }

  bool get _hasOutcome =>
      _pairing.status == PairingStatus.connected ||
      _pairing.status == PairingStatus.pairedOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.pairTitle, textAlign: TextAlign.center),
      scrollable: true,
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      content: SizedBox(
        width: 600,
        child: ListenableBuilder(
          listenable: _pairing,
          builder: (context, _) => _hasOutcome
              ? PairingResult(
                  pairing: _pairing,
                  devices: widget.devices,
                  onPairAnother: _pairAnother,
                  onOpen: (device) => Navigator.pop(context, device),
                )
              : _buildMethods(context),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  Widget _buildMethods(BuildContext context) {
    final l10n = context.l10n;
    ButtonSegment<PairingMethod> segment(
      PairingMethod value,
      String label,
      IconData icon,
    ) => ButtonSegment(value: value, label: Text(label), icon: Icon(icon));

    return Column(
      spacing: 16,
      children: [
        SegmentedButton<PairingMethod>(
          segments: [
            segment(PairingMethod.qr, l10n.methodQr, Icons.qr_code_2),
            segment(PairingMethod.code, l10n.methodCode, Icons.pin),
            segment(PairingMethod.usb, l10n.methodUsb, Icons.usb),
          ],
          selected: {_method},
          onSelectionChanged: (selection) => _choose(selection.single),
        ),
        _buildPane(),
        _PairingFooter(pairing: _pairing),
      ],
    );
  }

  Widget _buildPane() => switch (_method) {
    PairingMethod.qr => QrPane(payload: _pairing.qrPayload),
    PairingMethod.code => CodeForm(onSubmit: _pairing.pairWithCode),
    PairingMethod.usb => UsbPane(
      devices: widget.devices,
      onSwitch: _pairing.switchToWifi,
    ),
  };
}

/// The outcome of pairing, when there is one, above the network hint.
class _PairingFooter extends StatelessWidget {
  const _PairingFooter({required this.pairing});

  final PairingController pairing;

  String? _status(AppLocalizations l10n) => switch (pairing.status) {
    PairingStatus.idle => null,
    PairingStatus.working => l10n.pairWorking,
    PairingStatus.connected || PairingStatus.pairedOnly => null,
    PairingStatus.failed => switch (pairing.error) {
      final error? => describeError(l10n, error),
      null => l10n.errorCommandUnknown,
    },
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: pairing,
    builder: (context, _) => Column(
      children: [
        if (_status(context.l10n) case final message?)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(message, textAlign: TextAlign.center),
            ),
          ),
        Text(
          context.l10n.sameNetwork,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
