import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/byte_size.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../domain/remote_entry.dart';
import '../file_listing.dart';
import '../files_controller.dart';
import 'file_commands.dart';
import 'file_headings.dart';
import 'file_row.dart';

/// How much is ticked and what to do with it.
class FileSelectionBar extends StatelessWidget {
  const FileSelectionBar({
    super.key,
    required this.files,
    required this.listing,
    required this.dialogs,
    required this.isWide,
  });

  final FilesController files;
  final FileListing listing;
  final FileDialogs dialogs;

  /// Whether the actions have room for their names.
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = listing.selection;
    final isAll = entries.length == listing.visible.length;
    return Container(
      height: FileHeadings.height,
      padding: const EdgeInsets.symmetric(horizontal: FileColumns.inset),
      child: Row(
        children: [
          SizedBox.square(
            dimension: FileColumns.tick,
            child: Checkbox(
              tristate: true,
              value: isAll ? true : null,
              semanticLabel: isAll ? l10n.clearSelection : l10n.selectAll,
              onChanged: (_) =>
                  isAll ? listing.clearSelection() : listing.selectAll(),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                _describe(l10n, entries),
                style: Theme.of(context).textTheme.labelLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          ..._buildActions(context, entries),
          IconButton(
            tooltip: l10n.clearSelection,
            icon: const Icon(Icons.close),
            onPressed: listing.clearSelection,
          ),
        ],
      ),
    );
  }

  /// "3 selected · 12 MB". The size is left out when folders are among them,
  /// as theirs is not known.
  String _describe(AppLocalizations l10n, List<RemoteEntry> entries) {
    final selected = l10n.selectedCount(entries.length);
    if (entries.any((entry) => entry.isDirectory)) {
      return selected;
    }
    final bytes = entries.fold(0, (sum, entry) => sum + entry.size);
    return l10n.selectedWithSize(selected, formatBytes(l10n, bytes));
  }

  List<Widget> _buildActions(BuildContext context, List<RemoteEntry> entries) {
    final l10n = context.l10n;
    Widget action(IconData icon, String label, VoidCallback run) {
      final onPressed = files.isBusy ? null : run;
      return isWide
          ? TextButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
            )
          : IconButton(tooltip: label, onPressed: onPressed, icon: Icon(icon));
    }

    return [
      action(
        Icons.download,
        l10n.downloadFiles,
        () => downloadEntries(context, files, entries, dialogs),
      ),
      action(Icons.copy, l10n.copyFiles, () => files.copy(entries)),
      action(Icons.content_cut, l10n.cutFiles, () => files.cut(entries)),
      action(
        Icons.delete_outline,
        l10n.remove,
        () => confirmDelete(context, files, entries),
      ),
    ];
  }
}
