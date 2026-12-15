import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../apps_controller.dart';
import 'app_icon.dart';

class AppList extends StatelessWidget {
  const AppList({super.key, required this.apps});

  final AppsController apps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = apps.apps;
    if (visible.isEmpty) {
      return Center(child: apps.isLoading ? null : Text(l10n.noApps));
    }
    return ListView.builder(
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final app = visible[index];
        return ListTile(
          key: ValueKey(app.packageName),
          leading: AppIcon(apps.icon(app.packageName)),
          title: Text(app.packageName),
          subtitle: switch (app.versionCode) {
            final code? => Text(l10n.appVersionCode(code)),
            null => null,
          },
          selected: apps.selected == app.packageName,
          selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
          onTap: () => report(context, apps.select(app.packageName)),
        );
      },
    );
  }
}
