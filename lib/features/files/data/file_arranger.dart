import '../../../core/adb/adb_client.dart';
import '../../../core/copy_meter.dart';
import '../../../core/transfer.dart';
import '../domain/remote_entry.dart';
import 'app_data.dart';
import 'file_repository.dart';

/// Renames, copies and moves files that stay on the device. The caller picks
/// destinations that are free, as the device would replace what is there.
final class FileArranger {
  const FileArranger(this._adb, this._files);

  static const Duration _timeout = Duration(hours: 1);

  final AdbClient _adb;
  final FileRepository _files;

  /// Gives [source] the path [destination]. Files that pass between two
  /// owners, such as an app's private folder and shared storage, are copied
  /// and then deleted.
  Future<void> move(
    String serial,
    String source,
    String destination, {
    CopyListener? onProgress,
  }) async {
    if (_isSameOwner(source, destination)) {
      final paths = '${shellQuote(source)} ${shellQuote(destination)}';
      return _run(serial, '${runAsPrefix(source)}mv $paths');
    }
    await copy(serial, source, destination, onProgress: onProgress);
    await _files.delete(serial, [source]);
  }

  /// Copies a file, or a folder with its contents. A copy that fails is
  /// removed again, so that half a file does not pass for a whole one.
  Future<void> copy(
    String serial,
    String source,
    String destination, {
    CopyListener? onProgress,
  }) async {
    try {
      await measureCopy(
        copy: () => _copy(serial, source, destination),
        total: () => _files.remoteSize(serial, source),
        copied: () => _files.remoteSize(serial, destination),
        onProgress: onProgress ?? (_) {},
      );
    } on AdbException {
      await _discard(serial, destination);
      rethrow;
    }
  }

  Future<void> _copy(String serial, String source, String destination) {
    if (_isSameOwner(source, destination)) {
      final paths = '${shellQuote(source)} ${shellQuote(destination)}';
      return _run(serial, '${runAsPrefix(source)}cp -R $paths');
    }
    return _copyAcross(serial, source, destination);
  }

  /// No single user can read one side and write the other, so the files go
  /// through a temporary folder.
  Future<void> _copyAcross(String serial, String source, String destination) {
    final staging = AppDataStaging(_adb);
    return staging.withFolder(serial, (folder) async {
      if (privatePackage(source) == null) {
        await _run(serial, 'cp -R ${shellQuote(source)} $folder/');
      } else {
        await staging.export(serial, source, folder);
      }
      final arrived = '$folder/${nameOfRemote(source)}';
      final name = nameOfRemote(destination);
      final staged = '$folder/$name';
      if (staged != arrived) {
        await _run(serial, 'mv ${shellQuote(arrived)} ${shellQuote(staged)}');
      }
      if (privatePackage(destination) == null) {
        final paths = '${shellQuote(staged)} ${shellQuote(destination)}';
        await _run(serial, 'cp -R $paths');
      } else {
        await staging.import(serial, folder, name, parentOfRemote(destination));
      }
    });
  }

  /// The failure that led here matters more than one while tidying up.
  Future<void> _discard(String serial, String path) async {
    try {
      await _files.delete(serial, [path]);
    } on AdbException {
      return;
    }
  }

  bool _isSameOwner(String a, String b) =>
      privatePackage(a) == privatePackage(b);

  Future<void> _run(String serial, String command) => _adb.output(
    ['-s', serial, 'shell', command],
    timeout: _timeout,
    announce: true,
  );
}
