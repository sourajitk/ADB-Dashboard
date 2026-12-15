/// A program that the app can download and keep up to date.
enum Tool { adb, scrcpy }

enum ChecksumAlgorithm { sha1, sha256 }

/// The checksum a publisher gives for a download, in lower-case hex.
final class Checksum {
  const Checksum(this.algorithm, this.hex);

  final ChecksumAlgorithm algorithm;
  final String hex;
}

/// A version of a tool that can be downloaded for this computer.
final class ToolRelease {
  const ToolRelease({
    required this.tool,
    required this.version,
    required this.url,
    required this.checksum,
    this.sizeBytes,
  });

  final Tool tool;
  final String version;
  final Uri url;
  final Checksum checksum;
  final int? sizeBytes;
}

/// A tool that has been downloaded and unpacked.
final class InstalledTool {
  const InstalledTool({
    required this.tool,
    required this.version,
    required this.executable,
  });

  final Tool tool;
  final String version;
  final String executable;
}

/// Why a tool could not be checked for, downloaded or installed.
enum ToolFailure {
  network,
  noChecksum,
  checksumMismatch,
  damagedArchive,
  storage,
}

final class ToolException implements Exception {
  const ToolException(this.failure, [this.detail = '']);

  final ToolFailure failure;

  /// Technical detail, for the log and not for the user.
  final String detail;

  @override
  String toString() => 'ToolException(${failure.name}): $detail';
}

/// Orders dotted version numbers such as `37.0.4` and `5.1`. Parts that are
/// not numbers count as 0, and a missing part as 0.
int compareVersions(String a, String b) {
  List<int> parts(String version) => [
    for (final part in version.split('.')) int.tryParse(part) ?? 0,
  ];
  final left = parts(a);
  final right = parts(b);
  for (var i = 0; i < left.length || i < right.length; i++) {
    final order = (i < left.length ? left[i] : 0).compareTo(
      i < right.length ? right[i] : 0,
    );
    if (order != 0) {
      return order;
    }
  }
  return 0;
}
