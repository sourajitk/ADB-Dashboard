import 'app_info.dart';

/// What the app list is narrowed to.
final class AppFilter {
  const AppFilter({
    this.query = '',
    this.debuggableOnly = false,
    this.runningOnly = false,
  });

  /// Part of a name or package name, in lower case.
  final String query;
  final bool debuggableOnly;
  final bool runningOnly;

  AppFilter copyWith({
    String? query,
    bool? debuggableOnly,
    bool? runningOnly,
  }) => AppFilter(
    query: query ?? this.query,
    debuggableOnly: debuggableOnly ?? this.debuggableOnly,
    runningOnly: runningOnly ?? this.runningOnly,
  );

  /// A filter whose data the device did not give ([running] is null, or
  /// [hasMetadata] is false) is ignored, so that it cannot hide every app.
  bool matches(
    AppInfo app, {
    required Set<String>? running,
    required bool hasMetadata,
  }) =>
      (app.name.toLowerCase().contains(query) ||
          app.packageName.toLowerCase().contains(query)) &&
      (!debuggableOnly || !hasMetadata || app.isDebuggable) &&
      (!runningOnly || (running?.contains(app.packageName) ?? true));
}
