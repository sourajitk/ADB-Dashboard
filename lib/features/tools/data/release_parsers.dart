import 'dart:convert';

import '../domain/tool.dart';
import 'host_system.dart';

final RegExp _platformTools = RegExp(
  r'<remotePackage path="platform-tools">([\s\S]*?)</remotePackage>',
);
final RegExp _archive = RegExp(r'<archive>([\s\S]*?)</archive>');
final RegExp _sha1 = RegExp(r'^[0-9a-f]{40}$');
final RegExp _sha256 = RegExp(r'^[0-9a-f]{64}$');

String? _tag(String xml, String name) =>
    RegExp('<$name[^>]*>([^<]*)</$name>').firstMatch(xml)?[1]?.trim();

/// The Android SDK Platform-Tools (which hold adb) for [host], from Google's
/// repository manifest. Null when there is no build for [host]: Google
/// makes none for Linux on arm64.
ToolRelease? parsePlatformTools(String manifest, HostSystem? host, Uri base) {
  final os = switch (host) {
    null => null,
    HostSystem(os: HostOs.macos) => 'macosx',
    HostSystem(os: HostOs.windows) => 'windows',
    HostSystem(os: HostOs.linux, cpu: HostCpu.x64) => 'linux',
    HostSystem() => null,
  };
  final package = _platformTools.firstMatch(manifest)?[1];
  if (os == null || package == null) {
    return null;
  }
  final major = _tag(package, 'major');
  final minor = _tag(package, 'minor');
  if (major == null || minor == null) {
    throw const ToolException(ToolFailure.network, 'No version in manifest');
  }
  final version = [major, minor, ?_tag(package, 'micro')].join('.');
  for (final match in _archive.allMatches(package)) {
    final archive = match[1]!;
    if (_tag(archive, 'host-os') != os) {
      continue;
    }
    final checksum = RegExp(r'<checksum type="sha1">([0-9A-Fa-f]+)</checksum>')
        .firstMatch(archive)?[1]
        ?.toLowerCase();
    final path = _tag(archive, 'url');
    if (checksum == null || !_sha1.hasMatch(checksum)) {
      throw const ToolException(ToolFailure.noChecksum);
    }
    if (path == null) {
      throw const ToolException(ToolFailure.network, 'No url in manifest');
    }
    return ToolRelease(
      tool: Tool.adb,
      version: version,
      url: base.resolve(path),
      checksum: Checksum(ChecksumAlgorithm.sha1, checksum),
      sizeBytes: int.tryParse(_tag(archive, 'size') ?? ''),
    );
  }
  return null;
}

/// The name that scrcpy's release files for [host] start with.
String? _scrcpyPrefix(HostSystem host) => switch (host) {
  HostSystem(os: HostOs.macos, cpu: HostCpu.arm64) => 'scrcpy-macos-aarch64-',
  HostSystem(os: HostOs.macos, cpu: HostCpu.x64) => 'scrcpy-macos-x86_64-',
  HostSystem(os: HostOs.windows, cpu: HostCpu.x64) => 'scrcpy-win64-',
  HostSystem(os: HostOs.windows, cpu: HostCpu.arm64) => 'scrcpy-winarm64-',
  HostSystem(os: HostOs.linux, cpu: HostCpu.x64) => 'scrcpy-linux-x86_64-',
  HostSystem() => null,
};

/// scrcpy for [host], from the JSON of GitHub's "latest release". Null when
/// there is no build for [host].
ToolRelease? parseScrcpy(String json, HostSystem? host) {
  final prefix = host == null ? null : _scrcpyPrefix(host);
  if (prefix == null) {
    return null;
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(json);
  } on FormatException catch (error) {
    throw ToolException(ToolFailure.network, error.message);
  }
  if (decoded is! Map<String, Object?>) {
    throw const ToolException(ToolFailure.network, 'Unexpected release');
  }
  final tag = decoded['tag_name'];
  final assets = decoded['assets'];
  if (tag is! String || assets is! List<Object?>) {
    throw const ToolException(ToolFailure.network, 'Unexpected release');
  }
  for (final asset in assets.whereType<Map<String, Object?>>()) {
    final name = asset['name'];
    if (name is String && name.startsWith(prefix)) {
      return _scrcpyAsset(tag, asset);
    }
  }
  return null;
}

ToolRelease _scrcpyAsset(String tag, Map<String, Object?> asset) {
  final digest = asset['digest'];
  final url = asset['browser_download_url'];
  final hex = digest is String && digest.startsWith('sha256:')
      ? digest.substring('sha256:'.length).toLowerCase()
      : null;
  if (hex == null || !_sha256.hasMatch(hex)) {
    throw const ToolException(ToolFailure.noChecksum);
  }
  if (url is! String) {
    throw const ToolException(ToolFailure.network, 'No download address');
  }
  final size = asset['size'];
  return ToolRelease(
    tool: Tool.scrcpy,
    version: tag.startsWith('v') ? tag.substring(1) : tag,
    url: Uri.parse(url),
    checksum: Checksum(ChecksumAlgorithm.sha256, hex),
    sizeBytes: size is int ? size : null,
  );
}
