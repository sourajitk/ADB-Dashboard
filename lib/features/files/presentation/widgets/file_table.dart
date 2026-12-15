import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../files_controller.dart';
import 'file_row.dart';

/// The folder's contents in a card under column headings.
class FileTable extends StatelessWidget {
  const FileTable({super.key, required this.files, required this.dialogs});

  final FilesController files;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final entries = files.entries;
    if (entries.isEmpty) {
      final l10n = context.l10n;
      final empty = files.isAppList ? l10n.noDebuggableApps : l10n.emptyFolder;
      return Center(child: files.isLoading ? null : Text(empty));
    }
    // The card ends after its last row when the rows do not fill the page.
    return Align(
      alignment: Alignment.topCenter,
      child: Card.filled(
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _Headings(),
            const Divider(height: 1),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: entries.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) => FileRow(
                  key: ValueKey(entries[index].name),
                  entry: entries[index],
                  files: files,
                  dialogs: dialogs,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Headings extends StatelessWidget {
  const _Headings();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget heading(double width, String text) =>
        SizedBox(width: width, child: Text(text));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: FileColumns.inset,
        vertical: 12,
      ),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        child: Row(
          children: [
            Expanded(child: Text(l10n.columnName)),
            heading(FileColumns.size, l10n.columnSize),
            heading(FileColumns.modified, l10n.columnModified),
            // Starts above the first icon, which sits inside its button.
            SizedBox(
              width: FileColumns.actions,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(l10n.columnActions),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
