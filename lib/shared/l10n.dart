import 'package:material_ui/material_ui.dart';

import '../core/adb/adb_client.dart';
import '../l10n/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

String describeError(AppLocalizations l10n, AdbException error) =>
    switch (error.failure) {
      AdbFailure.notFound => l10n.errorAdbNotFound,
      AdbFailure.timedOut => l10n.errorTimedOut,
      AdbFailure.commandFailed =>
        error.detail.isEmpty
            ? l10n.errorCommandUnknown
            : l10n.errorCommand(error.detail),
    };

/// Shows a snackbar for the outcome of [action]: the failure, or [success].
Future<void> report(
  BuildContext context,
  Future<AdbException?> action, {
  String? success,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final error = await action;
  final message = error == null ? success : describeError(l10n, error);
  if (message != null && messenger.mounted) {
    // A failure takes longer to read than "Done".
    final seconds = error == null ? 2 : 6;
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: seconds),
      ),
    );
  }
}
