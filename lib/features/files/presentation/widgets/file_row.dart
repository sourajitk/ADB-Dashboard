import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/byte_size.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../domain/remote_entry.dart';
import '../files_controller.dart';
import 'file_commands.dart';
import 'file_format.dart';

/// Column sizes shared by the rows and the headings of the file table.
abstract final class FileColumns {
  static const double size = 88;
  static const double modified = 144;

  /// Two icon buttons.
  static const double actions = 88;
  static const double inset = 16;
}

/// One file or folder. Folders open on a click.
class FileRow extends StatelessWidget {
  const FileRow({
    super.key,
    required this.entry,
    required this.files,
    required this.dialogs,
  });

  final RemoteEntry entry;
  final FilesController files;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      onTap: entry.isBrowsable
          ? () => files.open(joinRemote(files.path, entry.name))
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FileColumns.inset,
          vertical: 12,
        ),
        child: Row(
          children: [
            _FileIcon(iconFor(entry)),
            const SizedBox(width: 12),
            Expanded(child: _name(context)),
            _cell(
              FileColumns.size,
              entry.isDirectory
                  ? l10n.notAvailable
                  : formatBytes(l10n, entry.size),
            ),
            _cell(FileColumns.modified, _modified(context)),
            SizedBox(width: FileColumns.actions, child: _actions(context)),
          ],
        ),
      ),
    );
  }

  String _modified(BuildContext context) => entry.modified.isEmpty
      ? context.l10n.notAvailable
      : formatModified(
          entry.modified,
          Localizations.localeOf(context).toString(),
          now: DateTime.now(),
        );

  Widget _name(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        entry.name,
        style: Theme.of(context).textTheme.titleSmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      if (entry.permissions.isNotEmpty)
        Text(entry.permissions, style: monospace),
    ],
  );

  Widget _cell(double width, String text) => SizedBox(
    width: width,
    child: Text(
      text,
      style: monospace,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );

  /// An app's private folder is opened, not downloaded or deleted.
  Widget? _actions(BuildContext context) {
    if (entry.isApp) {
      return null;
    }
    final l10n = context.l10n;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.download(entry.name),
          icon: const Icon(Icons.download),
          onPressed: files.transfer == null
              ? () => downloadEntry(context, files, entry, dialogs)
              : null,
        ),
        _Menu(entry: entry, files: files),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.entry, required this.files});

  final RemoteEntry entry;
  final FilesController files;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.copy),
          onPressed: () =>
              copyPath(context, joinRemote(files.path, entry.name)),
          child: Text(l10n.copyPath),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.delete_outline),
          onPressed: () => confirmDelete(context, files, entry),
          child: Text(l10n.remove),
        ),
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: l10n.moreActions(entry.name),
        icon: const Icon(Icons.more_vert),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}

class _FileIcon extends StatelessWidget {
  const _FileIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: AppDimensions.controlHeight,
        child: Icon(icon, color: colors.onPrimaryContainer),
      ),
    );
  }
}
