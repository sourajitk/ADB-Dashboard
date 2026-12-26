import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../file_listing.dart';
import '../files_controller.dart';
import 'file_headings.dart';
import 'file_row.dart';
import 'file_selection_bar.dart';

/// The folder's contents in a card under column headings, whose place the
/// actions take while something is ticked.
class FileTable extends StatelessWidget {
  const FileTable({
    super.key,
    required this.files,
    required this.listing,
    required this.dialogs,
  });

  final FilesController files;
  final FileListing listing;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final entries = listing.visible;
    if (entries.isEmpty) {
      return Center(child: files.isLoading ? null : _buildEmpty(context));
    }
    // The card ends after its last row when the rows do not fill the page.
    return Align(
      alignment: Alignment.topCenter,
      child: Card.filled(
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= FileColumns.wide;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (listing.selection.isEmpty)
                  FileHeadings(
                    listing: listing,
                    isWide: isWide,
                    canSelect: !files.isAppList,
                  )
                else
                  FileSelectionBar(
                    files: files,
                    listing: listing,
                    dialogs: dialogs,
                    isWide: isWide,
                  ),
                const Divider(height: 1),
                Flexible(child: _buildRows(isWide: isWide)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRows({required bool isWide}) {
    final entries = listing.visible;
    return ListView.separated(
      shrinkWrap: true,
      itemCount: entries.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) => FileRow(
        key: ValueKey(entries[index].name),
        entry: entries[index],
        files: files,
        listing: listing,
        dialogs: dialogs,
        isWide: isWide,
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final l10n = context.l10n;
    if (files.isAppList && files.entries.isEmpty) {
      return Text(l10n.noDebuggableApps);
    }
    if (files.entries.isNotEmpty) {
      return Text(l10n.noFileMatches);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [Text(l10n.emptyFolder), Text(l10n.emptyFolderHint)],
    );
  }
}
