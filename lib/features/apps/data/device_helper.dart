import '../../../core/adb/adb_client.dart';

/// Runs the program in `tool/app_helper` on a device, for what adb has no
/// command for. It is pushed for each use and removed again.
final class DeviceHelper {
  const DeviceHelper(this._adb, this._file);

  final AdbClient _adb;

  /// The path of the helper on this computer.
  final Future<String> Function() _file;

  /// Pushes the helper. The caller must [HelperSession.close] the session.
  Future<HelperSession> open(String serial) async {
    // A unique name lets two uses run without removing each other's helper.
    final remote =
        '/data/local/tmp/adb_dashboard_helper_'
        '${DateTime.now().microsecondsSinceEpoch}.jar';
    await _adb.output(['-s', serial, 'push', await _file(), remote]);
    return HelperSession._(_adb, serial, remote);
  }
}

/// The helper while it is on a device.
final class HelperSession {
  const HelperSession._(this._adb, this._serial, this._remote);

  static const String _class = 'io.github.sourajitk.adbdashboard.AppHelper';
  static final RegExp _safeArgument = RegExp(r'^[A-Za-z0-9_.]+$');

  final AdbClient _adb;
  final String _serial;
  final String _remote;

  /// Returns what the helper printed. Arguments reach a shell, so only plain
  /// words such as package names are accepted.
  Future<String> run(List<String> arguments) =>
      _adb.shell(_serial, _command(arguments));

  /// Like [run], but a helper that crashed still gives what it had printed.
  Future<AdbOutput> runPartly(
    List<String> arguments, {
    required Duration timeout,
  }) =>
      _adb.run(['-s', _serial, 'shell', _command(arguments)], timeout: timeout);

  String _command(List<String> arguments) {
    if (!arguments.every(_safeArgument.hasMatch)) {
      throw ArgumentError.value(arguments, 'arguments', 'Not plain words');
    }
    return 'CLASSPATH=$_remote app_process /system/bin $_class '
        '${arguments.join(' ')}';
  }

  Future<void> close() async {
    await _adb.run(['-s', _serial, 'shell', 'rm -f $_remote']);
  }
}
