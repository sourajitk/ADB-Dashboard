import '../../../core/adb/adb_client.dart';
import '../../../core/copy_meter.dart';
import '../../../core/transfer.dart';
import '../domain/remote_entry.dart';
import 'local_size.dart';

final RegExp _listing = RegExp(
  r'^([bcdlps-][rwxsStT-]{9})[+.]?\s+\d+\s+\S+\s+\S+\s+'
  r'(\d+)(?:,\s*\d+)?\s+(\d{4}-\d{2}-\d{2} \d{2}:\d{2}) (.+)$',
);

/// Parses `ls -lA`: folders first, then by name.
List<RemoteEntry> parseListing(String output) {
  final entries = <RemoteEntry>[];
  for (final line in output.split('\n')) {
    final match = _listing.firstMatch(line.replaceAll('\r', ''));
    if (match == null) {
      continue;
    }
    final permissions = match[1]!;
    final name = permissions.startsWith('l')
        ? match[4]!.split(' -> ').first
        : match[4]!;
    entries.add(
      RemoteEntry(
        name: name,
        permissions: permissions,
        size: int.parse(match[2]!),
        modified: match[3]!,
      ),
    );
  }
  return entries..sort((a, b) {
    if (a.isDirectory != b.isDirectory) {
      return a.isDirectory ? -1 : 1;
    }
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
}

/// File operations on one device.
final class FileRepository {
  const FileRepository(this._adb, {this._localSize = localSize});

  static const Duration _transferTimeout = Duration(hours: 1);

  final AdbClient _adb;

  /// Measures a file on this computer.
  final Future<int?> Function(String path) _localSize;

  Future<List<RemoteEntry>> list(String serial, String path) async {
    // The trailing slash makes `ls` follow a link to a folder.
    final directory = path.endsWith('/') ? path : '$path/';
    return parseListing(
      await _adb.shell(serial, 'ls -lA ${shellQuote(directory)}'),
    );
  }

  Future<void> pull(
    String serial,
    String remote,
    String localDirectory, {
    CopyListener? onProgress,
  }) {
    final local = '$localDirectory/${remote.split('/').last}';
    return _copy(
      ['-s', serial, 'pull', remote, localDirectory],
      total: () => remoteSize(serial, remote),
      copied: () => _localSize(local),
      onProgress: onProgress,
    );
  }

  Future<void> push(
    String serial,
    String localPath,
    String remoteDirectory, {
    CopyListener? onProgress,
  }) {
    final name = localPath.split(RegExp(r'[/\\]')).last;
    return _copy(
      ['-s', serial, 'push', localPath, '$remoteDirectory/'],
      total: () => _localSize(localPath),
      copied: () => remoteSize(serial, '$remoteDirectory/$name'),
      onProgress: onProgress,
    );
  }

  /// The bytes in the file or folder at [path] on the device, or null if
  /// there is nothing there to read.
  Future<int?> remoteSize(String serial, String path) async {
    try {
      final output = await _adb.shell(
        serial,
        'find -H ${shellQuote(path)} -type f -exec stat -c %s {} +',
      );
      return output
          .split('\n')
          .fold<int>(0, (sum, line) => sum + (int.tryParse(line.trim()) ?? 0));
    } on AdbException {
      return null;
    }
  }

  Future<void> _copy(
    List<String> arguments, {
    required Future<int?> Function() total,
    required Future<int?> Function() copied,
    required CopyListener? onProgress,
  }) {
    Future<void> copy() =>
        _adb.output(arguments, timeout: _transferTimeout, announce: true);
    return onProgress == null
        ? copy()
        : measureCopy(
            copy: copy,
            total: total,
            copied: copied,
            onProgress: onProgress,
          );
  }

  Future<void> makeDirectory(String serial, String path) =>
      _adb.shell(serial, 'mkdir ${shellQuote(path)}', announce: true);

  Future<void> delete(String serial, String path) =>
      _adb.shell(serial, 'rm -rf ${shellQuote(path)}', announce: true);
}
