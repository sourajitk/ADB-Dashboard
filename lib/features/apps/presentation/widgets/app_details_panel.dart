import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../domain/app_info.dart';
import '../apps_controller.dart';
import 'app_commands.dart';
import 'app_icon.dart';
import 'deep_link_field.dart';
import 'permission_list.dart';

/// Actions, permissions and deep-link testing for the selected app.
class AppDetailsPanel extends StatelessWidget {
  const AppDetailsPanel({super.key, required this.apps, required this.dialogs});

  final AppsController apps;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final app = apps.selected;
    if (app == null) {
      return Center(
        child: apps.isLoading ? null : Text(context.l10n.selectApp),
      );
    }
    return Align(
      alignment: Alignment.topCenter,
      child: Card.filled(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: _sections(context, app),
          ),
        ),
      ),
    );
  }

  List<Widget> _sections(BuildContext context, AppInfo app) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final package = app.packageName;
    final heading = theme.textTheme.titleSmall?.copyWith(
      color: theme.colorScheme.primary,
    );
    return [
      Row(
        spacing: 12,
        children: [
          AppIcon(apps.icon(package)),
          Expanded(child: Text(app.name, style: theme.textTheme.titleLarge)),
        ],
      ),
      SelectableText(
        app.isDebuggable ? l10n.debuggablePackage(package) : package,
        style: monospace,
      ),
      _ActionButtons(apps: apps, package: package, dialogs: dialogs),
      Text(l10n.permissions, style: heading),
      PermissionList(
        permissions: apps.permissions,
        onChanged: apps.isBusy
            ? null
            : (permission, {required granted}) => report(
                context,
                apps.setPermission(package, permission.name, granted: granted),
              ),
      ),
      Text(l10n.deepLink, style: heading),
      DeepLinkField(
        key: ValueKey(package),
        onOpen: (link) => report(context, apps.openLink(package, link)),
      ),
    ];
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.apps,
    required this.package,
    required this.dialogs,
  });

  final AppsController apps;
  final String package;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    VoidCallback? whenIdle(VoidCallback action) => apps.isBusy ? null : action;
    Widget pair(Widget first, Widget second) => Row(
      spacing: 8,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        pair(
          FilledButton.tonal(
            onPressed: whenIdle(() => report(context, apps.restart(package))),
            child: Text(l10n.restart),
          ),
          FilledButton.tonal(
            onPressed: whenIdle(() => report(context, apps.forceStop(package))),
            child: Text(l10n.forceStop),
          ),
        ),
        pair(
          OutlinedButton(
            onPressed: whenIdle(() => saveApk(context, apps, package, dialogs)),
            child: Text(l10n.saveApk),
          ),
          OutlinedButton(
            onPressed: whenIdle(() => confirmClearData(context, apps, package)),
            child: Text(l10n.clearData),
          ),
        ),
        // Last and in the color of danger, apart from the harmless ones.
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: whenIdle(() => confirmUninstall(context, apps, package)),
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.uninstall),
        ),
      ],
    );
  }
}
