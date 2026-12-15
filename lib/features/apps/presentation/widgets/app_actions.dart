import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../apps_controller.dart';

class AppActions extends StatelessWidget {
  const AppActions({
    super.key,
    required this.apps,
    required this.name,
    required this.dialogs,
  });

  final AppsController apps;
  final String name;
  final FileDialogs dialogs;

  Future<void> _clearData(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.clearDataTitle(name),
      body: l10n.clearDataBody,
      action: l10n.clearData,
    );
    if (confirmed && context.mounted) {
      await report(context, apps.clearData(name), success: l10n.actionDone);
    }
  }

  Future<void> _uninstall(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.uninstallTitle(name),
      body: l10n.uninstallBody,
      action: l10n.uninstall,
    );
    if (confirmed && context.mounted) {
      await report(context, apps.uninstall(name), success: l10n.actionDone);
    }
  }

  Future<void> _save(BuildContext context) async {
    final directory = await dialogs.pickDirectory();
    if (directory != null && context.mounted) {
      await report(
        context,
        apps.saveApks(name, directory),
        success: context.l10n.actionDone,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Two equal columns, so that every action is the same size.
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, icon, onPressed) in _actions(context))
            SizedBox(
              width: (constraints.maxWidth - 8) / 2,
              child: FilledButton.tonalIcon(
                onPressed: apps.isBusy ? null : onPressed,
                icon: Icon(icon),
                label: Text(label, overflow: TextOverflow.ellipsis),
              ),
            ),
        ],
      ),
    );
  }

  List<(String, IconData, VoidCallback)> _actions(BuildContext context) {
    final l10n = context.l10n;
    return [
      (
        l10n.launch,
        Icons.play_arrow,
        () {
          report(context, apps.launch(name)).ignore();
        },
      ),
      (
        l10n.forceStop,
        Icons.stop,
        () {
          report(context, apps.forceStop(name)).ignore();
        },
      ),
      (l10n.saveApk, Icons.download, () => _save(context)),
      (
        l10n.clearData,
        Icons.cleaning_services,
        () {
          _clearData(context).ignore();
        },
      ),
      (
        l10n.uninstall,
        Icons.delete_outline,
        () {
          _uninstall(context).ignore();
        },
      ),
    ];
  }
}
