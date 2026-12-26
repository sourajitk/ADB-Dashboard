import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/byte_size.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../domain/remote_entry.dart';
import '../file_listing.dart';
import '../files_controller.dart';
import 'file_format.dart';
import 'file_menu.dart';

/// Column sizes shared by the rows and the headings of the file table.
abstract final class FileColumns {
  static const double tick = 40;
  static const double permissions = 104;
  static const double size = 88;
  static const double modified = 152;

  /// One icon button.
  static const double menu = 40;
  static const double inset = 12;

  /// Narrower tables leave out the permissions.
  static const double wide = 720;
}

/// One file or folder. A click opens a folder and ticks a file; with Shift,
/// Ctrl or Command held it ticks either. A right click opens the menu.
class FileRow extends StatelessWidget {
  const FileRow({
    super.key,
    required this.entry,
    required this.files,
    required this.listing,
    required this.dialogs,
    required this.isWide,
  });

  final RemoteEntry entry;
  final FilesController files;
  final FileListing listing;
  final FileDialogs dialogs;
  final bool isWide;

  void _click() {
    final keys = HardwareKeyboard.instance;
    final canTick = !entry.isApp;
    if (canTick && keys.isShiftPressed) {
      listing.selectTo(entry);
    } else if (canTick && (keys.isControlPressed || keys.isMetaPressed)) {
      listing.toggle(entry);
    } else if (entry.isBrowsable) {
      files.open(joinRemote(files.path, entry.name)).ignore();
    } else {
      listing.toggle(entry);
    }
  }

  /// The menu of a ticked row acts on everything ticked.
  List<Widget> _menu(BuildContext context) => fileMenu(
    context,
    files: files,
    dialogs: dialogs,
    entries: listing.isSelected(entry) ? listing.selection : [entry],
  );

  @override
  Widget build(BuildContext context) {
    final isSelected = listing.isSelected(entry);
    final colors = Theme.of(context).colorScheme;
    return MenuAnchor(
      menuChildren: entry.isApp ? const [] : _menu(context),
      builder: (context, menu, _) => Material(
        color: isSelected ? colors.secondaryContainer : Colors.transparent,
        child: InkWell(
          onTap: _click,
          onSecondaryTapDown: entry.isApp
              ? null
              : (details) => menu.open(position: details.localPosition),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FileColumns.inset,
              vertical: 4,
            ),
            child: Row(children: _cells(context, isSelected: isSelected)),
          ),
        ),
      ),
    );
  }

  List<Widget> _cells(BuildContext context, {required bool isSelected}) {
    final l10n = context.l10n;
    return [
      // Rows of apps have nothing to tick but keep the same height.
      SizedBox.square(
        dimension: FileColumns.tick,
        child: entry.isApp
            ? null
            : Checkbox(
                value: isSelected,
                semanticLabel: l10n.selectItem(entry.name),
                onChanged: (_) => HardwareKeyboard.instance.isShiftPressed
                    ? listing.selectTo(entry)
                    : listing.toggle(entry),
              ),
      ),
      const SizedBox(width: 4),
      _FileIcon(entry),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          entry.name,
          style: Theme.of(context).textTheme.titleSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      if (isWide) _cell(FileColumns.permissions, entry.permissions),
      _cell(
        FileColumns.size,
        entry.isDirectory ? l10n.notAvailable : formatBytes(l10n, entry.size),
      ),
      _cell(FileColumns.modified, describeModified(context, entry)),
      SizedBox(
        width: FileColumns.menu,
        child: entry.isApp ? null : _MenuButton(entry: entry, menu: _menu),
      ),
    ];
  }

  Widget _cell(double width, String text) => SizedBox(
    width: width,
    child: Text(
      text,
      style: monospace,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

/// Opens the same menu as a right click, below the button.
class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.entry, required this.menu});

  final RemoteEntry entry;
  final List<Widget> Function(BuildContext context) menu;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: menu(context),
    builder: (context, controller, _) => IconButton(
      tooltip: context.l10n.moreActions(entry.name),
      icon: const Icon(Icons.more_vert),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
  );
}

class _FileIcon extends StatelessWidget {
  const _FileIcon(this.entry);

  static const double _size = 32;

  final RemoteEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Folders stand out, as they are the ones that open.
    final isFolder = entry.isBrowsable;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isFolder
            ? colors.primaryContainer
            : colors.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: _size,
        child: Icon(
          iconFor(entry),
          size: 18,
          color: isFolder ? colors.onPrimaryContainer : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
