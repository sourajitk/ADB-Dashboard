import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../file_listing.dart';
import '../files_controller.dart';
import 'file_commands.dart';

/// The keys known from other file managers. They work while the focus is in
/// [child], so that they do not get in the way of typing elsewhere.
class FileShortcutKeys extends StatefulWidget {
  const FileShortcutKeys({
    super.key,
    required this.files,
    required this.listing,
    required this.child,
  });

  final FilesController files;
  final FileListing listing;
  final Widget child;

  @override
  State<FileShortcutKeys> createState() => _FileShortcutKeysState();
}

class _FileShortcutKeysState extends State<FileShortcutKeys> {
  final _focus = FocusNode(debugLabel: 'Files');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Map<ShortcutActivator, VoidCallback> _bindings() {
    final FileShortcutKeys(:files, :listing) = widget;
    final isMac = defaultTargetPlatform == TargetPlatform.macOS;
    SingleActivator command(LogicalKeyboardKey key) =>
        SingleActivator(key, meta: isMac, control: !isMac);
    void withSelection(VoidCallback action) {
      if (listing.selection.isNotEmpty && !files.isBusy) {
        action();
      }
    }

    void delete() => withSelection(
      () => confirmDelete(context, files, listing.selection).ignore(),
    );
    return {
      command(LogicalKeyboardKey.keyA): listing.selectAll,
      command(LogicalKeyboardKey.keyC): () =>
          withSelection(() => files.copy(listing.selection)),
      command(LogicalKeyboardKey.keyX): () =>
          withSelection(() => files.cut(listing.selection)),
      command(LogicalKeyboardKey.keyV): () {
        if (files.canPaste) {
          pasteFiles(context, files).ignore();
        }
      },
      const SingleActivator(LogicalKeyboardKey.delete): delete,
      if (isMac) command(LogicalKeyboardKey.backspace): delete,
      const SingleActivator(LogicalKeyboardKey.f2): () {
        if (listing.selection case [final entry]) {
          renameEntry(context, files, entry).ignore();
        }
      },
      const SingleActivator(LogicalKeyboardKey.f5): () =>
          files.reload().ignore(),
      const SingleActivator(LogicalKeyboardKey.escape): listing.clearSelection,
      SingleActivator(
        LogicalKeyboardKey.arrowUp,
        meta: isMac,
        alt: !isMac,
      ): () {
        if (files.path != '/') {
          files.up().ignore();
        }
      },
    };
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: _bindings(),
    child: Focus(
      focusNode: _focus,
      autofocus: true,
      // Clicking a row does not move the focus by itself.
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _focus.requestFocus(),
        child: widget.child,
      ),
    ),
  );
}
