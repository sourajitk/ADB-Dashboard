import '../../../core/adb/adb_client.dart';
import '../../../core/transfer.dart';

enum ApkPhase {
  waiting,
  copying,
  installing,

  /// Installing for long enough that the phone may be waiting for the user.
  takingLong,

  /// The phone shows a screen that asks the user about the installation.
  confirming,
  done,
  failed;

  bool get isFinished => this == done || this == failed;
}

/// How far installing one APK on one device has got.
final class ApkInstall {
  const ApkInstall(
    this.fileName, {
    this.phase = ApkPhase.waiting,
    this.stats,
    this.error,
  });

  final String fileName;
  final ApkPhase phase;

  /// How far the copy to the device is, while [ApkPhase.copying].
  final CopyStats? stats;

  /// Why it failed, if it did.
  final AdbException? error;

  /// From 0 to 1. Copying is the first half; the second has no measure, as
  /// the device does not say how far it is.
  double get fraction => switch (phase) {
    ApkPhase.waiting => 0,
    ApkPhase.copying => (stats?.fraction ?? 0) / 2,
    ApkPhase.installing || ApkPhase.takingLong || ApkPhase.confirming => 0.5,
    ApkPhase.done || ApkPhase.failed => 1,
  };
}

/// Tells which phase an installation is in, with the copy's progress during
/// [ApkPhase.copying].
typedef InstallListener = void Function(ApkPhase phase, [CopyStats? stats]);
