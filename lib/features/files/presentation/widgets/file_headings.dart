import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../domain/file_sort.dart';
import '../file_listing.dart';
import 'file_row.dart';

/// The column headings. Clicking one sorts by it, and again turns it around.
class FileHeadings extends StatelessWidget {
  const FileHeadings({
    super.key,
    required this.listing,
    required this.isWide,
    required this.canSelect,
  });

  /// The height of this row and of the bar that takes its place.
  static const double height = 48;

  final FileListing listing;
  final bool isWide;
  final bool canSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: FileColumns.inset),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        child: Row(
          children: [
            SizedBox.square(
              dimension: FileColumns.tick,
              child: canSelect
                  ? Checkbox(
                      value: false,
                      semanticLabel: l10n.selectAll,
                      onChanged: (_) => listing.selectAll(),
                    )
                  : null,
            ),
            const SizedBox(width: 4),
            Expanded(child: _heading(context, FileSortKey.name)),
            if (isWide)
              SizedBox(
                width: FileColumns.permissions,
                child: Text(l10n.permissions),
              ),
            SizedBox(
              width: FileColumns.size,
              child: _heading(context, FileSortKey.size),
            ),
            SizedBox(
              width: FileColumns.modified,
              child: _heading(context, FileSortKey.modified),
            ),
            const SizedBox(width: FileColumns.menu),
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, FileSortKey key) {
    final l10n = context.l10n;
    final FileSort(key: current, :isAscending) = listing.sort;
    final label = switch (key) {
      FileSortKey.name => l10n.columnName,
      FileSortKey.size => l10n.columnSize,
      FileSortKey.modified => l10n.columnModified,
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        borderRadius: appRadius,
        onTap: () => listing.sortBy(key),
        child: SizedBox(
          height: AppDimensions.controlHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              if (key == current)
                Icon(
                  isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  semanticLabel: isAscending
                      ? l10n.sortedAscending
                      : l10n.sortedDescending,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
