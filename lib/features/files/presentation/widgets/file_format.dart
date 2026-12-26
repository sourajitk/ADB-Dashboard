import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../domain/remote_entry.dart';

// Not const: IconData defines its own equality.
final Map<IconData, Set<String>> _types = {
  Icons.image_outlined: {'png', 'jpg', 'jpeg', 'gif', 'webp', 'heic', 'bmp'},
  Icons.movie_outlined: {'mp4', 'mkv', 'webm', 'mov', '3gp', 'avi'},
  Icons.audio_file_outlined: {'mp3', 'm4a', 'ogg', 'flac', 'wav', 'opus'},
  Icons.description_outlined: {'txt', 'log', 'json', 'xml', 'md', 'csv', 'pdf'},
  Icons.folder_zip_outlined: {'zip', 'tar', 'gz', '7z', 'rar', 'xz'},
  Icons.android: {'apk', 'apks', 'xapk'},
};

/// The icon that hints at what [entry] is.
IconData iconFor(RemoteEntry entry) {
  if (entry.isApp) {
    return Icons.android;
  }
  if (entry.isDirectory) {
    return Icons.folder_outlined;
  }
  if (entry.isLink) {
    return Icons.link;
  }
  final extension = entry.name.split('.').last.toLowerCase();
  for (final MapEntry(:key, :value) in _types.entries) {
    if (value.contains(extension)) {
      return key;
    }
  }
  return Icons.insert_drive_file_outlined;
}

/// "Dec 14, 11:02", with the year added when it is not this one. [modified]
/// is `yyyy-MM-dd HH:mm`, and is returned as it is if it is not.
String formatModified(String modified, String locale, {required DateTime now}) {
  final time = DateTime.tryParse(modified);
  if (time == null) {
    return modified;
  }
  final date = time.year == now.year
      ? DateFormat.MMMd(locale)
      : DateFormat.yMMMd(locale);
  return '${date.format(time)}, ${DateFormat.Hm(locale).format(time)}';
}

/// When [entry] was changed, for showing to the user.
String describeModified(BuildContext context, RemoteEntry entry) =>
    entry.modified.isEmpty
    ? context.l10n.notAvailable
    : formatModified(
        entry.modified,
        Localizations.localeOf(context).toString(),
        now: DateTime.now(),
      );
