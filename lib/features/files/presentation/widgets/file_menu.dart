import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../domain/remote_entry.dart';
import '../files_controller.dart';
import 'file_commands.dart';
import 'file_details_dialog.dart';

/// What can be done with [entries]; with several, only what suits them all.
List<Widget> fileMenu(
  BuildContext context, {
  required FilesController files,
  required FileDialogs dialogs,
  required List<RemoteEntry> entries,
}) {
  final l10n = context.l10n;
  final single = entries.length == 1 ? entries.single : null;
  final isIdle = !files.isBusy;
  Widget item(IconData icon, String label, VoidCallback onPressed) =>
      MenuItemButton(
        leadingIcon: Icon(icon),
        onPressed: isIdle ? onPressed : null,
        child: Text(label),
      );
  return [
    if (single != null && single.isBrowsable)
      item(
        Icons.folder_open,
        l10n.open,
        () => files.open(joinRemote(files.path, single.name)),
      ),
    item(
      Icons.download,
      l10n.downloadFiles,
      () => downloadEntries(context, files, entries, dialogs),
    ),
    const Divider(height: 8),
    if (single != null)
      item(
        Icons.drive_file_rename_outline,
        l10n.rename,
        () => renameEntry(context, files, single),
      ),
    item(Icons.copy, l10n.copyFiles, () => files.copy(entries)),
    item(Icons.content_cut, l10n.cutFiles, () => files.cut(entries)),
    item(
      Icons.delete_outline,
      l10n.remove,
      () => confirmDelete(context, files, entries),
    ),
    if (single != null) ...[
      const Divider(height: 8),
      item(
        Icons.link,
        l10n.copyPath,
        () => copyPath(context, joinRemote(files.path, single.name)),
      ),
      item(
        Icons.info_outline,
        l10n.details,
        () => showFileDetails(context, files, single).ignore(),
      ),
    ],
  ];
}
