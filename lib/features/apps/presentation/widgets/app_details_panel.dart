import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../domain/app_info.dart';
import '../apps_controller.dart';
import 'app_commands.dart';
import 'deep_link_field.dart';
import 'permission_list.dart';

/// Data, permissions and deep-link testing for the selected app.
class AppDetailsPanel extends StatelessWidget {
  const AppDetailsPanel({super.key, required this.apps});

  final AppsController apps;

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
      Text(app.name, style: theme.textTheme.titleLarge),
      SelectableText(
        app.isDebuggable ? l10n.debuggablePackage(package) : package,
        style: monospace,
      ),
      _DataButtons(apps: apps, package: package),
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

class _DataButtons extends StatelessWidget {
  const _DataButtons({required this.apps, required this.package});

  final AppsController apps;
  final String package;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy = apps.isBusy;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isBusy
                ? null
                : () => confirmClearData(context, apps, package),
            child: Text(l10n.clearData),
          ),
        ),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: isBusy
                ? null
                : () => report(context, apps.restart(package)),
            icon: const Icon(Icons.restart_alt),
            label: Text(l10n.restart),
          ),
        ),
      ],
    );
  }
}
