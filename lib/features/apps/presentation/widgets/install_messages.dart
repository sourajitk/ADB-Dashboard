import 'package:material_ui/material_ui.dart';

import '../../../../core/adb/adb_client.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../domain/install_problem.dart';

/// Says what went wrong with an installation and what to do about it, with
/// Android's own words behind it for looking them up.
String describeInstallError(AppLocalizations l10n, AdbException error) {
  final problem = problemOf(error);
  final advice = _advice(l10n, problem);
  if (advice == null) {
    return describeError(l10n, error);
  }
  final reason = reasonIn(error);
  return reason.isEmpty ? advice : l10n.apkFailureDetail(advice, reason);
}

String? _advice(AppLocalizations l10n, InstallProblem problem) =>
    switch (problem) {
      InstallProblem.downgrade => l10n.apkDowngrade,
      InstallProblem.differentSignature => l10n.apkDifferentSignature,
      InstallProblem.noSpace => l10n.apkNoSpace,
      InstallProblem.needsNewerAndroid => l10n.apkNeedsNewerAndroid,
      InstallProblem.madeForOldAndroid => l10n.apkMadeForOldAndroid,
      InstallProblem.wrongProcessor => l10n.apkWrongProcessor,
      InstallProblem.incompleteApp => l10n.apkIncompleteApp,
      InstallProblem.notAllowed => l10n.apkNotAllowed,
      InstallProblem.cancelled => l10n.apkCancelled,
      InstallProblem.blockedByCheck => l10n.apkBlockedByCheck,
      InstallProblem.damagedFile => l10n.apkDamagedFile,
      InstallProblem.unsigned => l10n.apkUnsigned,
      InstallProblem.testOnly => l10n.apkTestOnly,
      InstallProblem.conflictsWithApp => l10n.apkConflictsWithApp,
      InstallProblem.missingFeature => l10n.apkMissingFeature,
      InstallProblem.disconnected => l10n.apkDisconnected,
      InstallProblem.noAnswer => l10n.apkNoAnswer,
      InstallProblem.refused => l10n.apkRefused,
      InstallProblem.other => null,
    };

/// Tells how installing [name] ended. A failure stays until it is closed, as
/// it says what to do next.
Future<void> reportInstall(
  BuildContext context,
  String name,
  Future<AdbException?> action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final error = await action;
  if (error != null && context.mounted) {
    await showMessage(
      context,
      title: l10n.apkNotInstalled(name),
      body: describeInstallError(l10n, error),
    );
  } else if (messenger.mounted) {
    // The page may be gone by now, but the outcome still matters.
    final message = error == null
        ? l10n.apkInstalledNamed(name)
        : l10n.apkNotInstalled(name);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
