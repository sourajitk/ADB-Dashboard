/// An installed package.
final class AppInfo {
  const AppInfo({required this.packageName, this.versionCode});

  final String packageName;
  final String? versionCode;
}

final class AppPermission {
  const AppPermission({required this.name, required this.isGranted});

  final String name;
  final bool isGranted;

  /// The last segment, for example `CAMERA`.
  String get shortName => name.split('.').last;
}

final class AppDetails {
  const AppDetails({
    this.versionName,
    this.isDebuggable = false,
    this.permissions = const [],
  });

  final String? versionName;
  final bool isDebuggable;

  /// Runtime permissions only; these are the ones that can be toggled.
  final List<AppPermission> permissions;
}
