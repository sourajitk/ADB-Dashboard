import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/file_name.dart';
import '../../../../shared/l10n.dart';
import '../../domain/remote_entry.dart';
import '../files_controller.dart';

/// Copies files and folders to a folder chosen by the user.
Future<void> downloadEntries(
  BuildContext context,
  FilesController files,
  List<RemoteEntry> entries,
  FileDialogs dialogs,
) async {
  final folder = files.path;
  final directory = await dialogs.pickDirectory();
  if (directory != null && context.mounted) {
    await report(
      context,
      files.pull(entries, directory, from: folder),
      success: context.l10n.actionDone,
    );
  }
}

/// Copies files from this computer into the folder shown, asking first if
/// that replaces something.
Future<void> uploadFiles(
  BuildContext context,
  FilesController files,
  List<String> paths,
) async {
  if (paths.isEmpty || files.isBusy) {
    return;
  }
  final l10n = context.l10n;
  final present = [for (final entry in files.entries) entry.name];
  final replaced = [
    for (final name in paths.map(fileName))
      if (isNameTaken(name, present)) name,
  ];
  final goesAhead =
      replaced.isEmpty ||
      await confirm(
        context,
        title: l10n.replaceTitle(replaced.length),
        body: l10n.replaceBody(replaced.join(', ')),
        action: l10n.replace,
      );
  if (goesAhead && context.mounted) {
    await report(context, files.push(paths), success: l10n.actionDone);
  }
}

/// Deletes files and folders, after asking.
Future<void> confirmDelete(
  BuildContext context,
  FilesController files,
  List<RemoteEntry> entries,
) async {
  if (entries.isEmpty || files.isBusy) {
    return;
  }
  final l10n = context.l10n;
  final confirmed = await confirm(
    context,
    title: entries.length == 1
        ? l10n.deleteTitle(entries.single.name)
        : l10n.deleteManyTitle(entries.length),
    body: l10n.deleteBody,
    action: l10n.remove,
  );
  if (confirmed && context.mounted) {
    await report(context, files.delete(entries));
  }
}

Future<void> renameEntry(
  BuildContext context,
  FilesController files,
  RemoteEntry entry,
) async {
  if (files.isBusy) {
    return;
  }
  final l10n = context.l10n;
  final others = [
    for (final other in files.entries)
      if (other.name != entry.name) other.name,
  ];
  final name = await promptText(
    context,
    title: l10n.renameTitle(entry.name),
    label: l10n.newName,
    action: l10n.rename,
    initial: entry.name,
    validate: (value) => !isValidRemoteName(value)
        ? l10n.nameInvalid
        : isNameTaken(value, others)
        ? l10n.nameTaken
        : null,
  );
  if (name != null && name != entry.name && context.mounted) {
    await report(context, files.rename(entry, name));
  }
}

Future<void> createFolder(BuildContext context, FilesController files) async {
  final l10n = context.l10n;
  final present = [for (final entry in files.entries) entry.name];
  final name = await promptText(
    context,
    title: l10n.newFolder,
    label: l10n.folderName,
    action: l10n.create,
    validate: (value) => !isValidRemoteName(value)
        ? l10n.nameInvalid
        : isNameTaken(value, present)
        ? l10n.nameTaken
        : null,
  );
  if (name != null && context.mounted) {
    await report(context, files.createFolder(name));
  }
}

Future<void> pasteFiles(BuildContext context, FilesController files) =>
    report(context, files.paste(), success: context.l10n.actionDone);

Future<void> copyPath(BuildContext context, String path) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.pathCopied;
  await Clipboard.setData(ClipboardData(text: path));
  if (messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
