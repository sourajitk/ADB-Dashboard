import 'dart:convert';

import '../../core/safe_change_notifier.dart';
import '../tools/data/tool_catalog.dart';
import '../tools/domain/tool.dart';
import 'about_info.dart';

enum AppUpdateStatus { unknown, checking, upToDate, available, failed }

/// Finds out, when asked, whether a newer version of this app is published.
final class AppUpdates extends SafeChangeNotifier {
  AppUpdates(this._fetch, {this._current = AboutInfo.version});

  static final Uri _latest = Uri.https(
    'api.github.com',
    '/repos${AboutInfo.source.path}/releases/latest',
  );
  static final RegExp _tag = RegExp(r'^v(\d+(?:\.\d+)*)$');

  final TextFetcher _fetch;
  final String _current;

  AppUpdateStatus _status = AppUpdateStatus.unknown;
  String? _newVersion;

  AppUpdateStatus get status => _status;

  /// The newer version, when [status] is [AppUpdateStatus.available].
  String? get newVersion => _newVersion;

  /// Where [version] can be downloaded. Built here rather than taken from the
  /// answer, so that the answer cannot send the user to another site.
  static Uri pageOf(String version) => Uri.https(
    AboutInfo.source.host,
    '${AboutInfo.source.path}/releases/tag/v$version',
  );

  Future<void> check() async {
    if (_status == AppUpdateStatus.checking) {
      return;
    }
    _set(AppUpdateStatus.checking);
    try {
      final latest = _parse(await _fetch(_latest));
      if (compareVersions(latest, _current) > 0) {
        _set(AppUpdateStatus.available, latest);
      } else {
        _set(AppUpdateStatus.upToDate);
      }
    } on ToolException {
      _set(AppUpdateStatus.failed);
    } on FormatException {
      _set(AppUpdateStatus.failed);
    }
  }

  void _set(AppUpdateStatus status, [String? newVersion]) {
    _status = status;
    _newVersion = newVersion;
    notifyListeners();
  }

  /// The version in the JSON of GitHub's "latest release".
  static String _parse(String json) {
    if (jsonDecode(json) case {'tag_name': final String tag}) {
      final version = _tag.firstMatch(tag)?[1];
      if (version != null) {
        return version;
      }
    }
    throw const FormatException('Unexpected release');
  }
}
