import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../../../shared/search_field.dart';
import '../../data/app_data.dart';
import '../../domain/locations.dart';
import '../file_listing.dart';
import '../files_controller.dart';
import 'file_commands.dart';

/// Where the user is, as steps that can each be gone back to, and what of it
/// is shown.
class FilePathBar extends StatelessWidget {
  const FilePathBar({super.key, required this.files, required this.listing});

  static const double _filterWidth = 176;

  final FilesController files;
  final FileListing listing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: appRadius,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.back,
              icon: const Icon(Icons.arrow_back),
              onPressed: files.canGoBack ? files.back : null,
            ),
            IconButton(
              tooltip: l10n.forward,
              icon: const Icon(Icons.arrow_forward),
              onPressed: files.canGoForward ? files.forward : null,
            ),
            IconButton(
              tooltip: l10n.upFolder,
              icon: const Icon(Icons.arrow_upward),
              onPressed: files.path == '/' ? null : files.up,
            ),
            // Scrolled to the end, so the current folder stays in view.
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Row(children: _steps(context)),
                ),
              ),
            ),
            SizedBox(
              width: _filterWidth,
              child: SearchField(
                // Another folder starts with an empty filter.
                key: ValueKey(files.path),
                hint: l10n.filterFolder,
                onChanged: listing.search,
              ),
            ),
            IconButton(
              tooltip: listing.showHidden ? l10n.hideHidden : l10n.showHidden,
              icon: Icon(
                listing.showHidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: listing.toggleHidden,
            ),
            IconButton(
              tooltip: l10n.copyPath,
              icon: const Icon(Icons.copy),
              onPressed: () => copyPath(context, files.path),
            ),
            IconButton(
              tooltip: l10n.refresh,
              icon: const Icon(Icons.refresh),
              onPressed: files.reload,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _steps(BuildContext context) => [
    for (final (index, crumb) in breadcrumbs(files.path).indexed) ...[
      if (index > 0) const Icon(Icons.chevron_right, size: 18),
      TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.controlHeight),
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          textStyle: monospace.copyWith(fontSize: 14),
        ),
        onPressed: () => files.open(crumb.path),
        child: Text(
          crumb.path == appDataRoot
              ? context.l10n.shortcutAppData
              : crumb.label,
        ),
      ),
    ],
  ];
}
