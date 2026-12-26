import 'dart:async';

import '../../../core/adb/adb_client.dart';
import '../../../shared/file_name.dart';
import '../../files/data/app_data.dart';
import '../../files/data/file_repository.dart';
import '../domain/apk_install.dart';

/// Apps whose screens ask the user to allow an installation: Google Play
/// Protect, Android's own installer and Xiaomi's security app.
final RegExp _prompt = RegExp(
  r'mCurrentFocus=.*[ /](com\.android\.vending|com\.miui\.securitycenter|'
  r'[\w.]*packageinstaller)/',
);

/// Whether [output], of `dumpsys window`, has such a screen in front.
bool showsInstallPrompt(String output) => _prompt.hasMatch(output);

/// Installs APKs in two steps, copy and install, unlike `adb install`, which
/// says nothing until it is done.
final class ApkInstaller {
  const ApkInstaller(this._adb, this._files);

  /// Long, as the phone may be waiting for the user to confirm.
  static const Duration _installTimeout = Duration(minutes: 5);
  static const Duration _checkInterval = Duration(seconds: 2);

  /// Checks after which an installation counts as [ApkPhase.takingLong].
  static const int _longAfterChecks = 5;

  final AdbClient _adb;
  final FileRepository _files;

  Future<void> install(
    String serial,
    String apkPath, {
    required InstallListener onProgress,
  }) {
    onProgress(ApkPhase.copying);
    return AppDataStaging(_adb).withFolder(serial, (folder) async {
      await _files.push(
        serial,
        apkPath,
        folder,
        onProgress: (stats) => onProgress(ApkPhase.copying, stats),
      );
      onProgress(ApkPhase.installing);
      await _watching(
        serial,
        onProgress,
        () => _install(serial, folder, fileName(apkPath)),
      );
    });
  }

  Future<void> _install(String serial, String folder, String name) async {
    final apk = shellQuote('$folder/$name');
    // Before Android 7 the system, not the shell, opens the file.
    final result = await _adb.run(
      [
        '-s',
        serial,
        'shell',
        'chmod 755 $folder; chmod 644 $apk; pm install -r $apk',
      ],
      timeout: _installTimeout,
      announce: true,
    );
    // Old versions of pm report a failure in words only.
    if (result.exitCode != 0 || !result.stdout.contains('Success')) {
      throw AdbException(AdbFailure.commandFailed, result.message);
    }
  }

  /// Runs [install] and meanwhile looks whether the phone asks the user
  /// something, as adb does not tell.
  Future<void> _watching(
    String serial,
    InstallListener onProgress,
    Future<void> Function() install,
  ) async {
    // A store that was already open is not asking about this installation.
    final wasShowing = await _isPromptShown(serial);
    var isDone = false;
    var isChecking = false;

    Future<void> check(int tick) async {
      isChecking = true;
      final isShown = !wasShowing && await _isPromptShown(serial);
      isChecking = false;
      if (!isDone) {
        onProgress(
          isShown
              ? ApkPhase.confirming
              : tick >= _longAfterChecks
              ? ApkPhase.takingLong
              : ApkPhase.installing,
        );
      }
    }

    final timer = Timer.periodic(_checkInterval, (timer) {
      if (!isChecking) {
        unawaited(check(timer.tick));
      }
    });
    try {
      await install();
    } finally {
      isDone = true;
      timer.cancel();
    }
  }

  Future<bool> _isPromptShown(String serial) async {
    try {
      return showsInstallPrompt(
        await _adb.shell(serial, 'dumpsys window | grep mCurrentFocus'),
      );
    } on AdbException {
      return false;
    }
  }
}
