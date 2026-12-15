import '../../../core/adb/adb_client.dart';

/// Where the private folders of apps are.
const String appDataRoot = '/data/data';

final RegExp _private = RegExp(r'^/data/data/([A-Za-z0-9_.]+)(?:/|$)');

/// The app whose private folder [path] is in. Only `run-as` that package can
/// read it, and only if the app is debuggable.
String? privatePackage(String path) => _private.firstMatch(path)?[1];

/// What a device command on [path] must start with.
String runAsPrefix(String path) => switch (privatePackage(path)) {
  final package? => 'run-as $package ',
  null => '',
};

/// Moves files in and out of private folders, which adb cannot reach, by way
/// of a temporary folder that only the adb shell user can open.
final class AppDataStaging {
  const AppDataStaging(this._adb);

  final AdbClient _adb;

  /// Gives [use] an empty folder on the device and removes it afterwards.
  Future<void> withFolder(
    String serial,
    Future<void> Function(String folder) use,
  ) async {
    final folder =
        '/data/local/tmp/adb_dashboard_files_'
        '${DateTime.now().microsecondsSinceEpoch}';
    await _adb.shell(serial, 'umask 077; mkdir $folder');
    try {
      await use(folder);
    } finally {
      await _adb.run(['-s', serial, 'shell', 'rm -rf $folder']);
    }
  }

  /// Copies the private [path], a file or a folder, into [folder]. It goes
  /// through `cat`, as the app may not write to the folder itself.
  Future<void> export(String serial, String path, String folder) {
    final cut = path.lastIndexOf('/');
    final archive = '$folder.tar';
    return _through(
      serial,
      archive,
      '${runAsPrefix(path)}tar -cf - -C ${shellQuote(path.substring(0, cut))} '
      '${shellQuote(path.substring(cut + 1))} | cat > $archive && '
      'tar -xf $archive -C $folder',
    );
  }

  /// Copies [name] from [folder] into the private folder [destination].
  Future<void> import(
    String serial,
    String folder,
    String name,
    String destination,
  ) {
    final archive = '$folder.tar';
    return _through(
      serial,
      archive,
      'tar -cf $archive -C $folder ${shellQuote(name)} && '
      'cat $archive | '
      '${runAsPrefix(destination)}tar -xf - -C ${shellQuote(destination)}',
    );
  }

  Future<void> _through(String serial, String archive, String command) async {
    try {
      await _adb.output(
        ['-s', serial, 'shell', 'umask 077; $command'],
        timeout: const Duration(hours: 1),
        announce: true,
      );
    } finally {
      await _adb.run(['-s', serial, 'shell', 'rm -f $archive']);
    }
  }
}
