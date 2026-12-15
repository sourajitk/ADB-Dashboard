import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../domain/tool.dart';
import '../tools_controller.dart';
import 'tool_row.dart';

/// Lists the tools with buttons to download and to check for updates. Used in
/// Settings and in the first-launch guide.
class ToolsPanel extends StatelessWidget {
  const ToolsPanel({super.key, required this.tools, this.intro});

  final ToolsController tools;

  /// Text above the list, if the panel is not under a heading of its own.
  final String? intro;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: tools,
    builder: (context, _) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(intro ?? l10n.toolsIntro),
          for (final tool in Tool.values)
            ToolRow(
              tool: tool,
              state: tools.stateOf(tool),
              onInstall: () => tools.install(tool),
            ),
          _buttons(context),
          Text(l10n.toolsSources, style: theme.textTheme.bodySmall),
          SelectableText(
            l10n.toolsFolder(tools.folder),
            style: theme.textTheme.bodySmall,
          ),
        ],
      );
    },
  );

  Widget _buttons(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: tools.isBusy ? null : tools.checkForUpdates,
          icon: const Icon(Icons.refresh),
          label: Text(l10n.toolsCheck),
        ),
        if (tools.hasWanted)
          FilledButton.icon(
            onPressed: tools.isBusy ? null : tools.installWanted,
            icon: const Icon(Icons.download),
            label: Text(
              tools.hasMissing ? l10n.toolsDownloadAll : l10n.toolsUpdateAll,
            ),
          ),
      ],
    );
  }
}
