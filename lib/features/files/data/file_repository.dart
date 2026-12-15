import '../../../core/adb/adb_client.dart';
import '../domain/remote_entry.dart';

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
  const FileRepository(this._adb);

  static const Duration _transferTimeout = Duration(hours: 1);

  final AdbClient _adb;

  Future<List<RemoteEntry>> list(String serial, String path) async {
    // The trailing slash makes `ls` follow a link to a folder.
    final directory = path.endsWith('/') ? path : '$path/';
    return parseListing(
      await _adb.shell(serial, 'ls -lA ${shellQuote(directory)}'),
    );
  }

  Future<void> pull(String serial, String remote, String localDirectory) =>
      _adb.output(
        ['-s', serial, 'pull', remote, localDirectory],
        timeout: _transferTimeout,
        announce: true,
      );

  Future<void> push(String serial, String localPath, String remoteDirectory) =>
      _adb.output(
        ['-s', serial, 'push', localPath, '$remoteDirectory/'],
        timeout: _transferTimeout,
        announce: true,
      );

  Future<void> makeDirectory(String serial, String path) =>
      _adb.shell(serial, 'mkdir ${shellQuote(path)}', announce: true);

  Future<void> delete(String serial, String path) =>
      _adb.shell(serial, 'rm -rf ${shellQuote(path)}', announce: true);
}
