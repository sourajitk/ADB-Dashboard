import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../domain/app_info.dart';
import '../apps_controller.dart';
import 'app_actions.dart';
import 'app_icon.dart';
import 'deep_link_field.dart';

/// Actions, permissions and deep-link testing for the selected app.
class AppDetailsPanel extends StatelessWidget {
  const AppDetailsPanel({super.key, required this.apps, required this.dialogs});

  final AppsController apps;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = apps.selected;
    if (name == null) {
      return Center(child: Text(l10n.selectApp));
    }
    final theme = Theme.of(context);
    final details = apps.details;
    final summary = [
      if (details?.versionName case final version?) l10n.versionName(version),
      if (details?.isDebuggable ?? false) l10n.debuggable,
    ].join(' · ');
    return Card.filled(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            spacing: 12,
            children: [
              AppIcon(apps.icon(name)),
              Expanded(
                child: SelectableText(name, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          Text(summary, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          AppActions(apps: apps, name: name, dialogs: dialogs),
          const SizedBox(height: 16),
          Text(l10n.permissions, style: theme.textTheme.titleSmall),
          if (details != null && details.permissions.isEmpty)
            Text(l10n.noPermissions),
          for (final permission
              in details?.permissions ?? const <AppPermission>[])
            SwitchListTile(
              key: ValueKey(permission.name),
              contentPadding: EdgeInsets.zero,
              title: Text(permission.shortName),
              value: permission.isGranted,
              onChanged: apps.isBusy
                  ? null
                  : (granted) => report(
                      context,
                      apps.setPermission(
                        name,
                        permission.name,
                        granted: granted,
                      ),
                    ),
            ),
          const SizedBox(height: 16),
          DeepLinkField(
            key: ValueKey(name),
            onOpen: (link) => report(context, apps.openLink(name, link)),
          ),
        ],
      ),
    );
  }
}
