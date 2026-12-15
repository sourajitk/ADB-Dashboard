import '../domain/tool.dart';
import 'host_system.dart';
import 'release_parsers.dart';

/// Reads a web page as text.
typedef TextFetcher = Future<String> Function(Uri url);

/// Where the latest version of each tool is announced.
abstract interface class ToolCatalog {
  /// The newest version for this computer, or null if there is no build for
  /// it. Throws [ToolException] when it cannot be found out.
  Future<ToolRelease?> latest(Tool tool);
}

final class OnlineToolCatalog implements ToolCatalog {
  const OnlineToolCatalog(this._fetch, this._host);

  static final Uri _sdkRepository = Uri.https(
    'dl.google.com',
    '/android/repository/',
  );
  static final Uri _sdkManifest = _sdkRepository.resolve('repository2-3.xml');
  static final Uri _scrcpyLatest = Uri.https(
    'api.github.com',
    '/repos/Genymobile/scrcpy/releases/latest',
  );

  final TextFetcher _fetch;
  final HostSystem? _host;

  @override
  Future<ToolRelease?> latest(Tool tool) async => switch (tool) {
    Tool.adb => parsePlatformTools(
      await _fetch(_sdkManifest),
      _host,
      _sdkRepository,
    ),
    Tool.scrcpy => parseScrcpy(await _fetch(_scrcpyLatest), _host),
  };
}
