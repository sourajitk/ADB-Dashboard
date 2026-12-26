import 'package:adb_dashboard/features/tools/domain/tool.dart';
import 'package:adb_dashboard/features/tools/presentation/tools_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_tools.dart';

InstalledTool _installed(Tool tool, String version) => InstalledTool(
  tool: tool,
  version: version,
  executable: '/data/${tool.name}',
);

ToolsController _controller({
  FakeToolCatalog? catalog,
  FakeToolDownloader? downloader,
  MemoryToolStore? store,
}) => ToolsController(
  catalog:
      catalog ??
      FakeToolCatalog({
        Tool.adb: releaseOf(Tool.adb, '37.0.4'),
        Tool.scrcpy: releaseOf(Tool.scrcpy, '5.1'),
      }),
  downloader: downloader ?? FakeToolDownloader(),
  store: store ?? MemoryToolStore(),
);

void main() {
  test('loads what is installed without asking the network', () async {
    final catalog = FakeToolCatalog({});
    final tools = _controller(
      catalog: catalog,
      store: MemoryToolStore([_installed(Tool.adb, '36.0.0')]),
    );
    await tools.load();

    expect(tools.pathOf(Tool.adb), '/data/adb');
    expect(tools.pathOf(Tool.scrcpy), isNull);
    expect(tools.hasMissing, isTrue);
    expect(catalog.checks, 0);
  });

  test('finds an update for what is installed', () async {
    final tools = _controller(
      store: MemoryToolStore([
        _installed(Tool.adb, '36.0.0'),
        _installed(Tool.scrcpy, '5.1'),
      ]),
    );
    await tools.load();
    await tools.checkForUpdates();

    expect(tools.stateOf(Tool.adb).hasUpdate, isTrue);
    expect(tools.stateOf(Tool.scrcpy).hasUpdate, isFalse);
    expect(tools.stateOf(Tool.scrcpy).isUpToDate, isTrue);
    expect(tools.hasWanted, isTrue);
    expect(tools.hasMissing, isFalse);
  });

  test('downloads and uses a tool, reporting how far it is', () async {
    final tools = _controller();
    await tools.load();
    final shares = <double?>[];
    tools.addListener(
      () => shares.add(tools.stateOf(Tool.adb).download?.fraction),
    );

    await tools.install(Tool.adb);

    expect(tools.pathOf(Tool.adb), '/data/tools/adb/37.0.4/run');
    expect(tools.stateOf(Tool.adb).phase, ToolPhase.idle);
    expect(shares, containsAllInOrder([null, 0.5, 1]));
    expect(tools.stateOf(Tool.adb).isWanted, isFalse);
  });

  test('installs everything that is wanted, one tool after another', () async {
    final downloader = FakeToolDownloader();
    final tools = _controller(downloader: downloader);
    await tools.load();
    await tools.installWanted();

    expect(downloader.downloaded, [Tool.adb, Tool.scrcpy]);
    expect(tools.hasWanted, isFalse);

    await tools.installWanted();
    expect(downloader.downloaded, hasLength(2), reason: 'nothing is wanted');
  });

  test('keeps the version in use when a download fails', () async {
    final tools = _controller(
      downloader: FakeToolDownloader(failure: ToolFailure.checksumMismatch),
      store: MemoryToolStore([_installed(Tool.adb, '36.0.0')]),
    );
    await tools.load();
    await tools.install(Tool.adb);

    final state = tools.stateOf(Tool.adb);
    expect(state.failure, ToolFailure.checksumMismatch);
    expect(state.phase, ToolPhase.idle);
    expect(state.installed?.version, '36.0.0');
  });

  test('reports a failed check on that tool, and clears it on retry', () async {
    final catalog = FakeToolCatalog({}, failure: ToolFailure.network);
    final tools = _controller(catalog: catalog);
    await tools.load();
    await tools.checkForUpdates();
    expect(tools.stateOf(Tool.scrcpy).failure, ToolFailure.network);
    expect(tools.isBusy, isFalse);

    catalog
      ..failure = null
      ..releases[Tool.scrcpy] = releaseOf(Tool.scrcpy, '5.1');
    await tools.checkForUpdates();
    expect(tools.stateOf(Tool.scrcpy).failure, isNull);
    expect(tools.stateOf(Tool.scrcpy).latest?.version, '5.1');
  });

  test('marks a tool with no build for this computer', () async {
    final tools = _controller(catalog: FakeToolCatalog({}));
    await tools.load();
    await tools.checkForUpdates();

    expect(tools.stateOf(Tool.adb).isUnsupported, isTrue);
    expect(tools.hasWanted, isFalse);
    expect(tools.hasMissing, isFalse);
  });

  test('ignores a second request while one is running', () async {
    final downloader = FakeToolDownloader();
    final tools = _controller(downloader: downloader);
    await tools.load();
    await Future.wait([tools.install(Tool.adb), tools.install(Tool.adb)]);

    expect(downloader.downloaded, [Tool.adb]);
  });
}
