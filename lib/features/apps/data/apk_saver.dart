import '../../../core/transfer.dart';
import '../../../shared/file_name.dart';
import '../../files/data/file_repository.dart';
import 'app_repository.dart';

/// Saves installed apps to this computer.
final class ApkSaver {
  const ApkSaver(this._apps, this._files);

  final AppRepository _apps;
  final FileRepository _files;

  /// Copies every APK of the package (split apps have several) into
  /// [directory], telling [onProgress] about each.
  Future<void> save(
    String serial,
    String package,
    String directory, {
    required void Function(Transfer transfer) onProgress,
  }) async {
    final paths = await _apps.apkPaths(serial, package);
    for (final (index, path) in paths.indexed) {
      final name = '$package-${fileName(path)}';
      final saving = Transfer(name, index: index + 1, count: paths.length);
      onProgress(saving);
      await _files.pullTo(
        serial,
        path,
        '$directory/$name',
        onProgress: (stats) => onProgress(saving.withStats(stats)),
      );
    }
  }
}
