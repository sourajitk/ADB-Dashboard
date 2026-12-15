import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../data/app_data.dart';
import '../../domain/locations.dart';
import '../files_controller.dart';

/// Jumps to the folders that are wanted most.
class FileShortcuts extends StatelessWidget {
  const FileShortcuts({super.key, required this.files});

  final FilesController files;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const home = FilesController.home;
    final places = [
      ('$home/Download', Icons.download, l10n.shortcutDownload),
      ('$home/Pictures', Icons.photo_library_outlined, l10n.shortcutPictures),
      ('$home/Movies', Icons.movie_outlined, l10n.shortcutMovies),
      (home, Icons.sd_card_outlined, l10n.shortcutInternal),
      (appDataRoot, Icons.folder_special_outlined, l10n.shortcutAppData),
    ];
    // The innermost place that holds the folder shown.
    final current = places
        .map((place) => place.$1)
        .where((path) => isWithin(files.path, path))
        .fold('', (best, path) => path.length > best.length ? path : best);
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Column(
        spacing: 4,
        children: [
          for (final (path, icon, label) in places)
            ListTile(
              // Leaves the labels as much room as possible.
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              horizontalTitleGap: 12,
              leading: Icon(icon),
              title: Text(label),
              selected: path == current,
              selectedTileColor: colors.secondaryContainer,
              selectedColor: colors.onSecondaryContainer,
              onTap: () => files.open(path),
            ),
        ],
      ),
    );
  }
}
