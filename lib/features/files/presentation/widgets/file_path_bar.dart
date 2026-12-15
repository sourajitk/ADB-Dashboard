import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../data/app_data.dart';
import '../../domain/locations.dart';
import '../files_controller.dart';
import 'file_commands.dart';

/// Where the user is, as steps that can each be gone back to.
class FilePathBar extends StatelessWidget {
  const FilePathBar({super.key, required this.files});

  final FilesController files;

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
