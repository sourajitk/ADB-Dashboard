import 'package:material_ui/material_ui.dart';

import '../../../shared/dialogs.dart';
import '../../../shared/file_dialogs.dart';
import '../../../shared/l10n.dart';
import '../domain/remote_entry.dart';
import 'files_controller.dart';

class FileTile extends StatelessWidget {
  const FileTile({
    super.key,
    required this.entry,
    required this.files,
    required this.dialogs,
  });

  final RemoteEntry entry;
  final FilesController files;
  final FileDialogs dialogs;

  Future<void> _download(BuildContext context) async {
    final directory = await dialogs.pickDirectory();
    if (directory != null && context.mounted) {
      await report(
        context,
        files.pull(entry, directory),
        success: context.l10n.actionDone,
      );
    }
  }

  Future<void> _delete(BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final icon = entry.isDirectory
        ? Icons.folder
        : entry.isLink
        ? Icons.link
        : Icons.insert_drive_file_outlined;
    final size = entry.isDirectory ? '' : '${_formatSize(entry.size)} · ';
    return ListTile(
      leading: Icon(icon),
      title: Text(entry.name),
      subtitle: Text('$size${entry.modified} · ${entry.permissions}'),
      onTap: entry.isBrowsable
          ? () => files.open(joinRemote(files.path, entry.name))
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.download(entry.name),
            icon: const Icon(Icons.download),
            onPressed: files.transfer == null ? () => _download(context) : null,
          ),
          IconButton(
            tooltip: l10n.remove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
