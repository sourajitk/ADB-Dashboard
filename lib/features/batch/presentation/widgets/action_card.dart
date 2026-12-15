import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/dialogs.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../../../shared/ticked_segmented_button.dart';
import '../../../devices/domain/device.dart';
import '../../domain/batch.dart';
import '../batch_controller.dart';

/// Picks what to do, and starts it.
class ActionCard extends StatefulWidget {
  const ActionCard({
    super.key,
    required this.batch,
    required this.devices,
    required this.dialogs,
  });

  final BatchController batch;
  final List<Device> devices;
  final FileDialogs dialogs;

  @override
  State<ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<ActionCard> {
  final _command = TextEditingController();
  BatchAction _action = BatchAction.installApk;
  String? _apk;

  @override
  void dispose() {
    _command.dispose();
    super.dispose();
  }

  List<Device> get _targets =>
      widget.devices.where(widget.batch.isSelected).toList();

  bool get _isReady => switch (_action) {
    BatchAction.installApk => _apk != null,
    BatchAction.runCommand => _command.text.trim().isNotEmpty,
    BatchAction.screenshot || BatchAction.reboot => true,
  };

  Future<void> _chooseApk() async {
    final path = await widget.dialogs.pickFile(extensions: ['apk']);
    if (path != null && mounted) {
      setState(() => _apk = path);
    }
  }

  /// Gathers what the action still needs, then runs it.
  Future<void> _run() async {
    final targets = _targets;
    final argument = switch (_action) {
      BatchAction.installApk => _apk,
      BatchAction.runCommand => _command.text.trim(),
      BatchAction.screenshot => await widget.dialogs.pickDirectory(),
      BatchAction.reboot => await _confirmReboot(),
    };
    if (argument != null && mounted) {
      await widget.batch.run(_action, targets, argument: argument);
    }
  }

  /// Returns null when the user backs out.
  Future<String?> _confirmReboot() async {
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.rebootManyTitle,
      body: l10n.rebootBody,
      action: l10n.reboot,
    );
    return confirmed ? '' : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = _targets.length;
    final canRun = count > 0 && _isReady && !widget.batch.isRunning;
    return SectionCard(
      title: l10n.chooseAction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          _buildSelector(l10n),
          ?_buildInput(l10n),
          FilledButton.icon(
            onPressed: canRun ? _run : null,
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.runOnDevices(count)),
          ),
        ],
      ),
    );
  }

  Widget _buildSelector(AppLocalizations l10n) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: TickedSegmentedButton<BatchAction>(
      options: {
        BatchAction.installApk: l10n.actionInstall,
        BatchAction.runCommand: l10n.runCommand,
        BatchAction.screenshot: l10n.screenshot,
        BatchAction.reboot: l10n.reboot,
      },
      selected: _action,
      onSelected: (action) => setState(() => _action = action),
    ),
  );

  Widget? _buildInput(AppLocalizations l10n) => switch (_action) {
    BatchAction.installApk => Row(
      spacing: 12,
      children: [
        OutlinedButton.icon(
          onPressed: _chooseApk,
          icon: const Icon(Icons.folder_open),
          label: Text(l10n.chooseApk),
        ),
        if (_apk case final apk?)
          Expanded(
            child: Text(
              apk.split(RegExp(r'[/\\]')).last,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    ),
    BatchAction.runCommand => TextField(
      controller: _command,
      decoration: InputDecoration(labelText: l10n.commandLabel),
      onChanged: (_) => setState(() {}),
    ),
    BatchAction.screenshot || BatchAction.reboot => null,
  };
}
