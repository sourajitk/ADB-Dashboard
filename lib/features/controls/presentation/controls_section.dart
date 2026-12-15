import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../core/adb/adb_client.dart';
import '../../../shared/adaptive_grid.dart';
import '../../../shared/l10n.dart';
import 'controls_controller.dart';
import 'widgets/ports_card.dart';
import 'widgets/settings_card.dart';
import 'widgets/simulate_card.dart';

/// Switches, simulated values and port rules for one device, shown as part of
/// a scrolling page.
class ControlsSection extends StatefulWidget {
  const ControlsSection({
    super.key,
    required this.serial,
    required this.services,
    required this.onChanged,
  });

  final String serial;
  final AppServices services;

  /// Called after a change, so that the rest of the page can read the device
  /// again.
  final VoidCallback onChanged;

  @override
  State<ControlsSection> createState() => _ControlsSectionState();
}

class _ControlsSectionState extends State<ControlsSection> {
  late final ControlsController _controls;

  @override
  void initState() {
    super.initState();
    _controls = ControlsController(
      widget.serial,
      controls: widget.services.controls,
      device: widget.services.deviceInfo,
    );
    _controls.load().ignore();
  }

  @override
  void dispose() {
    _controls.dispose();
    super.dispose();
  }

  /// Applies a change and shows the command that ran, or why it failed.
  Future<void> _apply(Future<AdbException?> Function() change) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final error = await change();
    final command = widget.services.commandLog.last;
    final message = error != null
        ? describeError(l10n, error)
        : command == null
        ? null
        : l10n.ranCommand(command);
    if (message != null && messenger.mounted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    if (mounted) {
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controls,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.pageGap,
      children: [
        _buildHeading(context),
        if (_controls.isBusy || _controls.isLoading)
          const LinearProgressIndicator(),
        ..._buildCards(context),
      ],
    ),
  );

  Widget _buildHeading(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        context.l10n.navControls,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      OutlinedButton.icon(
        onPressed: _controls.load,
        icon: const Icon(Icons.refresh),
        label: Text(context.l10n.refresh),
      ),
    ],
  );

  List<Widget> _buildCards(BuildContext context) {
    if (_controls.error case final error?) {
      return [Text(describeError(context.l10n, error))];
    }
    if (_controls.isLoading && _controls.settings.isEmpty) {
      return const [];
    }
    return [
      AdaptiveGrid(
        minItemWidth: 360,
        children: [
          SettingsCard(controls: _controls, onApply: _apply),
          SimulateCard(controls: _controls, onApply: _apply),
        ],
      ),
      PortsCard(controls: _controls, onApply: _apply),
    ];
  }
}
