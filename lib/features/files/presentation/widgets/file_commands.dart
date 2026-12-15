import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../domain/remote_entry.dart';
import '../files_controller.dart';

/// Copies a file or folder to a folder chosen by the user.
Future<void> downloadEntry(
  BuildContext context,
  FilesController files,
  RemoteEntry entry,
  FileDialogs dialogs,
) async {
  final directory = await dialogs.pickDirectory();
  if (directory != null && context.mounted) {
    await report(
      context,
      files.pull(entry, directory),
      success: context.l10n.actionDone,
    );
  }
}

/// Deletes a file or folder, after asking.
Future<void> confirmDelete(
  BuildContext context,
  FilesController files,
  RemoteEntry entry,
) async {
  final l10n = context.l10n;
  final confirmed = await confirm(
    context,
    title: l10n.deleteTitle(entry.name),
    body: l10n.deleteBody,
    action: l10n.remove,
  );
  if (confirmed && context.mounted) {
    await report(context, files.delete(entry));
  }
}

Future<void> copyPath(BuildContext context, String path) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.pathCopied;
  await Clipboard.setData(ClipboardData(text: path));
  if (messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
