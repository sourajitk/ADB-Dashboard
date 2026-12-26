import '../../../core/adb/adb_client.dart';

/// Why an APK could not be installed, as far as the user can act on it.
enum InstallProblem {
  downgrade,
  differentSignature,
  noSpace,
  needsNewerAndroid,
  madeForOldAndroid,
  wrongProcessor,
  incompleteApp,
  notAllowed,
  cancelled,
  blockedByCheck,
  damagedFile,
  unsigned,
  testOnly,
  conflictsWithApp,
  missingFeature,
  disconnected,
  noAnswer,

  /// Android refused with a code that is not explained here.
  refused,

  /// Not an answer from Android's installer at all.
  other,
}

final RegExp _failure = RegExp(r'Failure \[(.+)\]');
final RegExp _code = RegExp('INSTALL_(?:PARSE_)?FAILED_([A-Z_]+)');
final RegExp _noSpace = RegExp('No space left|not enough space');
final RegExp _disconnected = RegExp(
  "device (?:'.*' )?(?:not found|offline)|no devices|closed|"
  'connection reset|unauthorized',
);

/// Finds out what [error], from copying or installing an APK, is about.
InstallProblem problemOf(AdbException error) {
  if (error.failure == AdbFailure.timedOut) {
    return InstallProblem.noAnswer;
  }
  final code = _code.firstMatch(error.detail)?[1];
  if (code != null) {
    return _problemOfCode(code);
  }
  if (_noSpace.hasMatch(error.detail)) {
    return InstallProblem.noSpace;
  }
  return _disconnected.hasMatch(error.detail)
      ? InstallProblem.disconnected
      : InstallProblem.other;
}

/// The part of adb's message that names the reason: what Android put in
/// brackets, or else all of it.
String reasonIn(AdbException error) =>
    _failure.firstMatch(error.detail)?[1] ?? error.detail.trim();

/// The codes of Android's `PackageManager`, without their common start.
InstallProblem _problemOfCode(String code) => switch (code) {
  'VERSION_DOWNGRADE' => InstallProblem.downgrade,
  'UPDATE_INCOMPATIBLE' ||
  'SHARED_USER_INCOMPATIBLE' ||
  'INCONSISTENT_CERTIFICATES' => InstallProblem.differentSignature,
  'INSUFFICIENT_STORAGE' => InstallProblem.noSpace,
  'OLDER_SDK' => InstallProblem.needsNewerAndroid,
  'DEPRECATED_SDK_VERSION' || 'NEWER_SDK' => InstallProblem.madeForOldAndroid,
  'NO_MATCHING_ABIS' || 'CPU_ABI_INCOMPATIBLE' => InstallProblem.wrongProcessor,
  'MISSING_SPLIT' => InstallProblem.incompleteApp,
  'USER_RESTRICTED' => InstallProblem.notAllowed,
  'ABORTED' => InstallProblem.cancelled,
  'VERIFICATION_FAILURE' ||
  'VERIFICATION_TIMEOUT' => InstallProblem.blockedByCheck,
  'INVALID_APK' ||
  'NOT_APK' ||
  'BAD_MANIFEST' ||
  'MANIFEST_MALFORMED' ||
  'MANIFEST_EMPTY' ||
  'UNEXPECTED_EXCEPTION' => InstallProblem.damagedFile,
  'NO_CERTIFICATES' ||
  'CERTIFICATE_ENCODING' ||
  'BAD_SIGNATURE' => InstallProblem.unsigned,
  'TEST_ONLY' => InstallProblem.testOnly,
  'DUPLICATE_PERMISSION' ||
  'DUPLICATE_PERMISSION_GROUP' ||
  'CONFLICTING_PROVIDER' => InstallProblem.conflictsWithApp,
  'MISSING_FEATURE' ||
  'MISSING_SHARED_LIBRARY' => InstallProblem.missingFeature,
  _ => InstallProblem.refused,
};
