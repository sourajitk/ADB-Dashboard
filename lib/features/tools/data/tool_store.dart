import 'dart:io';

import 'package:archive/archive_io.dart';

import '../domain/tool.dart';

/// Where unpacked tools are kept.
abstract interface class ToolStore {
  /// The folder everything is kept in, for showing to the user.
  String get folder;

  Future<InstalledTool?> installed(Tool tool);

  /// Unpacks [archive] and makes it the version in use. Throws
  /// [ToolException] if that fails, leaving the version in use as it was.
  Future<InstalledTool> install(ToolRelease release, File archive);
}

final RegExp _safeVersion = RegExp(r'^[0-9A-Za-z._-]+$');

/// Unpacked size above which an archive is refused, in case it is made to
/// fill the disk. The largest real one is about 60 MB.
const int _maxUnpackedBytes = 500 * 1024 * 1024;

/// Keeps `<root>/<tool>/<version>/` for every version, and in
/// `<root>/<tool>/current` the one in use. A version in use is never
/// overwritten, as on Windows a running program cannot be replaced.
final class DiskToolStore implements ToolStore {
  const DiskToolStore(this._root);

  final Directory _root;

  @override
  String get folder => _root.path;

  Directory _toolFolder(Tool tool) => Directory('${_root.path}/${tool.name}');

  String _executableName(Tool tool) =>
      Platform.isWindows ? '${tool.name}.exe' : tool.name;

  @override
  Future<InstalledTool?> installed(Tool tool) async {
    try {
      final current = File('${_toolFolder(tool).path}/current');
      final version = (await current.readAsString()).trim();
      if (!_safeVersion.hasMatch(version)) {
        return null;
      }
      final executable = await _find(
        Directory('${_toolFolder(tool).path}/$version'),
        _executableName(tool),
      );
      return executable == null
          ? null
          : InstalledTool(
              tool: tool,
              version: version,
              executable: executable.path,
            );
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<InstalledTool> install(ToolRelease release, File archive) async {
    if (!_safeVersion.hasMatch(release.version)) {
      throw ToolException(ToolFailure.damagedArchive, release.version);
    }
    final tool = release.tool;
    final parent = _toolFolder(tool);
    final target = Directory('${parent.path}/${release.version}');
    final partial = Directory('${parent.path}/.${release.version}.partial');
    try {
      await parent.create(recursive: true);
      await _delete(partial);
      await _unpack(archive, partial);
      final executable = await _find(partial, _executableName(tool));
      if (executable == null) {
        throw ToolException(ToolFailure.damagedArchive, 'No ${tool.name}');
      }
      await _makeExecutable(executable);
      await _delete(target);
      await partial.rename(target.path);
      await _use(parent, release.version);
      await _prune(parent, keep: release.version);
    } on FileSystemException catch (error) {
      await _delete(partial);
      throw ToolException(ToolFailure.storage, error.message);
    } on ToolException {
      await _delete(partial);
      rethrow;
    }
    final installed = await this.installed(tool);
    if (installed == null) {
      throw const ToolException(ToolFailure.storage, 'Not found after install');
    }
    return installed;
  }

  Future<void> _unpack(File archive, Directory into) async {
    try {
      await extractFileToDisk(
        archive.path,
        into.path,
        // A damaged entry is an error, not something to skip.
        verify: true,
        maxSize: _maxUnpackedBytes,
      );
    } on FileSystemException {
      rethrow;
    } on Object catch (error) {
      // The package reports unreadable archives in its own ways.
      throw ToolException(ToolFailure.damagedArchive, '$error');
    }
  }

  /// The shallowest file called [name] under [folder].
  Future<File?> _find(Directory folder, String name) async {
    File? best;
    var bestDepth = 0;
    await for (final entry in folder.list(recursive: true)) {
      if (entry is! File ||
          !entry.path.endsWith('${Platform.pathSeparator}$name')) {
        continue;
      }
      final depth = entry.path.split(Platform.pathSeparator).length;
      if (best == null || depth < bestDepth) {
        best = entry;
        bestDepth = depth;
      }
    }
    return best;
  }

  Future<void> _makeExecutable(File file) async {
    if (!Platform.isWindows) {
      await Process.run('chmod', ['755', file.path]);
    }
  }

  /// Switches to [version] by replacing the pointer in one step.
  Future<void> _use(Directory parent, String version) async {
    final next = File('${parent.path}/.current.new');
    await next.writeAsString(version);
    await next.rename('${parent.path}/current');
  }

  /// Removes other versions. One that is still running stays, which is not
  /// worth reporting: the next update tries again.
  Future<void> _prune(Directory parent, {required String keep}) async {
    await for (final entry in parent.list()) {
      final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (entry is Directory && name != keep && !name.startsWith('.')) {
        await _delete(entry, quiet: true);
      }
    }
  }

  Future<void> _delete(Directory folder, {bool quiet = false}) async {
    try {
      await folder.delete(recursive: true);
    } on PathNotFoundException {
      return;
    } on FileSystemException {
      if (!quiet) {
        rethrow;
      }
    }
  }
}
