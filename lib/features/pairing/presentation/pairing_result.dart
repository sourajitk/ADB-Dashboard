import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/l10n.dart';
import '../../devices/domain/device.dart';
import '../../devices/presentation/devices_controller.dart';
import 'pairing_controller.dart';

/// What pairing achieved: which device connected and where, or that it only
/// paired. Looks the device up in [devices] to show its name and Android
/// version, which adb only reports after the connection.
class PairingResult extends StatefulWidget {
  const PairingResult({
    super.key,
    required this.pairing,
    required this.devices,
    required this.onPairAnother,
    required this.onOpen,
  });

  final PairingController pairing;
  final DevicesController devices;
  final VoidCallback onPairAnother;
  final ValueChanged<Device> onOpen;

  @override
  State<PairingResult> createState() => _PairingResultState();
}

class _PairingResultState extends State<PairingResult> {
  static const int _lookups = 3;

  Device? _device;
  bool _isReading = false;

  bool get _isConnected =>
      widget.pairing.status == PairingStatus.connected &&
      widget.pairing.connectedAddress != null;

  @override
  void initState() {
    super.initState();
    if (_isConnected) {
      _isReading = true;
      unawaited(_read(widget.pairing.connectedAddress!));
    }
  }

  /// The new device can take a moment to show up as online.
  Future<void> _read(String address) async {
    final host = address.substring(0, address.lastIndexOf(':'));
    Device? found;
    for (var i = 0; i < _lookups && mounted; i++) {
      await widget.devices.refresh();
      found = widget.devices.devices
          .where((d) => d.serial == address || d.serial.startsWith('$host:'))
          .firstOrNull;
      if (found?.isOnline ?? false) {
        break;
      }
      await Future<void>.delayed(const Duration(seconds: 1));
    }
    if (mounted) {
      setState(() {
        _device = found;
        _isReading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final device = _device;
    final address = widget.pairing.connectedAddress;
    return Column(
      spacing: 16,
      children: [
        _ResultIcon(isConnected: _isConnected),
        Semantics(
          liveRegion: true,
          child: Text(
            _isConnected ? l10n.pairResultTitle : l10n.pairPairedTitle,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        if (!_isConnected) Text(l10n.pairedOnly, textAlign: TextAlign.center),
        if (device != null)
          Text(device.name, style: theme.textTheme.titleLarge),
        if (_isReading) _buildReading(l10n),
        _buildDetails(context, device, address),
        _buildButtons(context, device),
      ],
    );
  }

  Widget _buildReading(AppLocalizations l10n) => Column(
    spacing: 8,
    children: [
      Text(l10n.pairReadingDetails),
      const SizedBox(width: 240, child: LinearProgressIndicator()),
    ],
  );

  Widget _buildDetails(BuildContext context, Device? device, String? address) {
    final l10n = context.l10n;
    final rows = <(String, String)>[
      if (device?.androidVersion case final version?)
        (
          l10n.detailAndroid,
          device?.apiLevel == null
              ? version
              : l10n.androidVersion(version, device!.apiLevel!),
        ),
      if (device != null) (l10n.columnSerial, device.serialNumber),
      (l10n.addressLabel, address ?? widget.pairing.pairedHost ?? ''),
      if (_isConnected) (l10n.columnLink, l10n.filterWifi),
    ];
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 8,
          children: [for (final (label, value) in rows) _Detail(label, value)],
        ),
      ),
    );
  }

  Widget _buildButtons(BuildContext context, Device? device) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: widget.onPairAnother,
          icon: const Icon(Icons.add),
          label: Text(l10n.pairAnother),
        ),
        if (device != null && device.isOnline)
          FilledButton.icon(
            onPressed: () => widget.onOpen(device),
            icon: const Icon(Icons.phone_android),
            label: Text(l10n.openOverview),
          ),
      ],
    );
  }
}

class _ResultIcon extends StatelessWidget {
  const _ResultIcon({required this.isConnected});

  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final status = Theme.of(context).extension<StatusColors>()!;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: 32,
        backgroundColor: isConnected ? status.success : status.info,
        foregroundColor: isConnected ? status.onSuccess : status.onInfo,
        child: Icon(isConnected ? Icons.check : Icons.link, size: 36),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: SelectableText(value)),
      ],
    );
  }
}
