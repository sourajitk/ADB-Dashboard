/// An installed package.
final class AppInfo {
  const AppInfo({
    required this.packageName,
    this.versionCode,
    this.label,
    this.versionName,
    this.sizeBytes,
    this.isDebuggable = false,
  });

  final String packageName;
  final String? versionCode;

  /// The name shown in the launcher, when the device could report it.
  final String? label;
  final String? versionName;

  /// The size of the APKs, not counting the app's data.
  final int? sizeBytes;
  final bool isDebuggable;

  String get name => label ?? packageName;

  String? get version => versionName ?? versionCode;

  /// This package with what [metadata] adds to it.
  AppInfo describedBy(AppMetadata? metadata) => metadata == null
      ? this
      : AppInfo(
          packageName: packageName,
          versionCode: versionCode,
          label: metadata.label,
          versionName: metadata.versionName,
          sizeBytes: metadata.sizeBytes,
          isDebuggable: metadata.isDebuggable,
        );
}

/// What the package list does not say about an app.
final class AppMetadata {
  const AppMetadata({
    this.label,
    this.versionName,
    this.sizeBytes,
    this.isDebuggable = false,
  });

  final String? label;
  final String? versionName;
  final int? sizeBytes;
  final bool isDebuggable;
}

final class AppPermission {
  const AppPermission({required this.name, required this.isGranted});

  final String name;
  final bool isGranted;

  /// The last segment in words, for example "Access fine location".
  String get title {
    final words = name.split('.').last.replaceAll('_', ' ').toLowerCase();
    return words.isEmpty
        ? name
        : '${words[0].toUpperCase()}${words.substring(1)}';
  }
}
