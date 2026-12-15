import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../apps_controller.dart';

/// Clears an app's data, after asking.
Future<void> confirmClearData(
  BuildContext context,
  AppsController apps,
  String package,
) async {
  final l10n = context.l10n;
  final confirmed = await confirm(
    context,
    title: l10n.clearDataTitle(package),
    body: l10n.clearDataBody,
    action: l10n.clearData,
  );
  if (confirmed && context.mounted) {
    await report(context, apps.clearData(package), success: l10n.actionDone);
  }
}

/// Uninstalls an app, after asking.
Future<void> confirmUninstall(
  BuildContext context,
  AppsController apps,
  String package,
) async {
  final l10n = context.l10n;
  final confirmed = await confirm(
    context,
    title: l10n.uninstallTitle(package),
    body: l10n.uninstallBody,
    action: l10n.uninstall,
  );
  if (confirmed && context.mounted) {
    await report(context, apps.uninstall(package), success: l10n.actionDone);
  }
}

/// Saves an app's APKs to a folder chosen by the user.
Future<void> saveApk(
  BuildContext context,
  AppsController apps,
  String package,
  FileDialogs dialogs,
) async {
  final directory = await dialogs.pickDirectory();
  if (directory != null && context.mounted) {
    await report(
      context,
      apps.saveApks(package, directory),
      success: context.l10n.actionDone,
    );
  }
}
