import '../../../core/adb/adb_client.dart';
import '../domain/app_info.dart';
import 'app_parsers.dart';

final RegExp _safeName = RegExp(r'^[A-Za-z0-9_.]+$');

/// Package operations on one device.
final class AppRepository {
  const AppRepository(this._adb);

  static const Duration _transferTimeout = Duration(minutes: 5);

  final AdbClient _adb;

  Future<List<AppInfo>> apps(String serial, {required bool system}) async {
    final scope = system ? '-s' : '-3';
    return parsePackageList(
      await _adb.shell(serial, 'pm list packages $scope --show-versioncode'),
    );
  }

  /// The runtime permissions, which are the ones that can be toggled.
  Future<List<AppPermission>> permissions(String serial, String name) async =>
      parsePermissions(
        await _adb.shell(serial, 'dumpsys package ${_checked(name)}'),
      );

  /// The packages that have a process right now.
  Future<Set<String>> runningPackages(String serial) async =>
      parseProcessPackages(await _adb.shell(serial, 'ps -A -o NAME'));

  Future<void> launch(String serial, String name) async => _shellExpecting(
    serial,
    'monkey -p ${_checked(name)} -c android.intent.category.LAUNCHER 1',
    (output) => !output.contains('No activities found'),
  );

  Future<void> forceStop(String serial, String name) async =>
      _adb.shell(serial, 'am force-stop ${_checked(name)}', announce: true);

  Future<void> clearData(String serial, String name) async => _shellExpecting(
    serial,
    'pm clear ${_checked(name)}',
    (output) => output.contains('Success'),
  );

  Future<void> uninstall(String serial, String name) async => _adb.output(
    ['-s', serial, 'uninstall', _checked(name)],
    timeout: _transferTimeout,
    announce: true,
  );

  Future<void> install(String serial, String apkPath) => _adb.output(
    ['-s', serial, 'install', '-r', apkPath],
    timeout: _transferTimeout,
    announce: true,
  );

  /// Copies every APK of the package (split apps have several) into
  /// [directory].
  Future<void> saveApks(String serial, String name, String directory) async {
    final output = await _adb.shell(serial, 'pm path ${_checked(name)}');
    final paths = [
      for (final line in output.split('\n'))
        if (line.trim().startsWith('package:'))
          line.trim().substring('package:'.length),
    ];
    for (final path in paths) {
      final file = path.split('/').last;
      await _adb.output(
        ['-s', serial, 'pull', path, '$directory/$name-$file'],
        timeout: _transferTimeout,
        announce: true,
      );
    }
  }

  Future<void> setPermission(
    String serial,
    String name,
    String permission, {
    required bool granted,
  }) async {
    final verb = granted ? 'grant' : 'revoke';
    await _adb.shell(
      serial,
      'pm $verb ${_checked(name)} ${_checked(permission)}',
      announce: true,
    );
  }

  Future<void> openLink(String serial, String name, String link) async =>
      _shellExpecting(
        serial,
        'am start -a android.intent.action.VIEW '
        '-d ${shellQuote(link)} ${_checked(name)}',
        (output) => !output.contains('Error:'),
      );

  Future<void> _shellExpecting(
    String serial,
    String command,
    bool Function(String output) succeeded,
  ) async {
    final result = await _adb.run([
      '-s',
      serial,
      'shell',
      command,
    ], announce: true);
    final output = '${result.stdout}\n${result.stderr}';
    if (result.exitCode != 0 || !succeeded(output)) {
      throw AdbException(AdbFailure.commandFailed, output.trim());
    }
  }

  String _checked(String name) {
    if (!_safeName.hasMatch(name)) {
      throw AdbException(AdbFailure.commandFailed, 'Invalid name: $name');
    }
    return name;
  }
}
