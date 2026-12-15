import 'dart:io';

import 'package:adb_dashboard/features/tools/data/http_downloads.dart';
import 'package:adb_dashboard/features/tools/data/tool_catalog.dart';
import 'package:adb_dashboard/features/tools/data/tool_store.dart';
import 'package:adb_dashboard/features/tools/domain/tool.dart';
import 'package:adb_dashboard/features/tools/presentation/tools_controller.dart';

ToolRelease releaseOf(Tool tool, String version) => ToolRelease(
  tool: tool,
  version: version,
  url: Uri.parse('https://example.test/${tool.name}-$version'),
  checksum: const Checksum(ChecksumAlgorithm.sha256, 'abc'),
);

/// Answers from a map; a tool without an entry has no build for this
/// computer. A [failure] makes every check fail.
final class FakeToolCatalog implements ToolCatalog {
  FakeToolCatalog(this.releases, {this.failure});

  final Map<Tool, ToolRelease> releases;
  ToolFailure? failure;
  int checks = 0;

  @override
  Future<ToolRelease?> latest(Tool tool) async {
    checks++;
    final failure = this.failure;
    if (failure != null) {
      throw ToolException(failure);
    }
    return releases[tool];
  }
}

/// A file that deletes without touching the disk, as widget tests cannot wait
/// for real file IO.
final class _FakeFile implements File {
  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async => this;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Reports some progress and hands back a file that is not read.
final class FakeToolDownloader implements ToolDownloader {
  FakeToolDownloader({this.failure});

  ToolFailure? failure;
  final List<Tool> downloaded = [];

  @override
  Future<File> download(
    ToolRelease release, {
    required void Function(int received, int? total) onProgress,
  }) async {
    final failure = this.failure;
    if (failure != null) {
      throw ToolException(failure);
    }
    onProgress(50, 100);
    onProgress(100, 100);
    downloaded.add(release.tool);
    return _FakeFile();
  }
}

/// Keeps what was installed in memory.
final class MemoryToolStore implements ToolStore {
  MemoryToolStore([Iterable<InstalledTool> existing = const []])
    : _installed = {for (final tool in existing) tool.tool: tool};

  final Map<Tool, InstalledTool> _installed;

  @override
  String get folder => '/data/tools';

  @override
  Future<InstalledTool?> installed(Tool tool) async => _installed[tool];

  @override
  Future<InstalledTool> install(ToolRelease release, File archive) async =>
      _installed[release.tool] = InstalledTool(
        tool: release.tool,
        version: release.version,
        executable: '/data/tools/${release.tool.name}/${release.version}/run',
      );
}

ToolsController fakeTools({
  FakeToolCatalog? catalog,
  Map<Tool, ToolRelease>? releases,
  MemoryToolStore? store,
  FakeToolDownloader? downloader,
}) => ToolsController(
  catalog:
      catalog ??
      FakeToolCatalog(
        releases ??
            {
              Tool.adb: releaseOf(Tool.adb, '37.0.4'),
              Tool.scrcpy: releaseOf(Tool.scrcpy, '5.1'),
            },
      ),
  downloader: downloader ?? FakeToolDownloader(),
  store: store ?? MemoryToolStore(),
);
