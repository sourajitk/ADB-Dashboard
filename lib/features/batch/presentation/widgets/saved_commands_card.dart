import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../../../shared/section_card.dart';
import '../../../devices/presentation/devices_controller.dart';
import '../../domain/batch.dart';
import '../batch_controller.dart';
import 'saved_command_dialog.dart';

class SavedCommandsCard extends StatelessWidget {
  const SavedCommandsCard({
    super.key,
    required this.batch,
    required this.devices,
  });

  final BatchController batch;
  final DevicesController devices;

  Future<void> _add(BuildContext context) async {
    final command = await showSavedCommandDialog(context);
    if (command != null) {
      await batch.addCommand(command);
    }
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.savedCommands,
    trailing: FilledButton.tonalIcon(
      onPressed: () => _add(context),
      icon: const Icon(Icons.add),
      label: Text(context.l10n.newSavedCommand),
    ),
    child: Column(
      children: [
        if (batch.saved.isEmpty) Text(context.l10n.noSavedCommands),
        for (final command in batch.saved) _buildTile(context, command),
      ],
    ),
  );

  Widget _buildTile(BuildContext context, SavedCommand command) {
    final l10n = context.l10n;
    final targets = devices.devices.where(batch.isSelected).toList();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(command.name),
      subtitle: Text(
        command.command,
        style: monospace,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          IconButton(
            tooltip: l10n.runCommandFor(command.name),
            icon: const Icon(Icons.play_arrow),
            onPressed: targets.isEmpty || batch.isRunning
                ? null
                : () => batch.run(
                    BatchAction.runCommand,
                    targets,
                    argument: command.command,
                  ),
          ),
          IconButton(
            tooltip: l10n.removeCommandFor(command.name),
            icon: const Icon(Icons.delete_outline),
            onPressed: () => batch.removeCommand(command),
          ),
        ],
      ),
    );
  }
}
