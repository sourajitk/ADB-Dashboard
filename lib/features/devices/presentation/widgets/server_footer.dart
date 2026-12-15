import 'package:material_ui/material_ui.dart';

import '../../../../core/adb/command_log.dart';
import '../../../../shared/l10n.dart';
import '../devices_controller.dart';

/// The last command that was run, and the server restart button.
class ServerFooter extends StatelessWidget {
  const ServerFooter({
    super.key,
    required this.controller,
    required this.commandLog,
  });

  final DevicesController controller;
  final CommandLog commandLog;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Expanded(
        child: ListenableBuilder(
          listenable: commandLog,
          builder: (context, _) => switch (commandLog.last) {
            final command? => SelectableText(
              '${context.l10n.lastCommand}: $command',
              maxLines: 1,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            null => const SizedBox.shrink(),
          },
        ),
      ),
      TextButton.icon(
        onPressed: () => report(context, controller.restartServer()),
        icon: const Icon(Icons.restart_alt),
        label: Text(context.l10n.restartServer),
      ),
    ],
  );
}
