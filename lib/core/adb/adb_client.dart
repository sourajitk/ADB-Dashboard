/// Why an adb command could not produce a result.
enum AdbFailure { notFound, timedOut, commandFailed }

/// Thrown when adb is missing, hangs, or reports an error.
final class AdbException implements Exception {
  const AdbException(this.failure, [this.detail = '']);

  final AdbFailure failure;

  /// adb's own message, when it gave one.
  final String detail;

  @override
  String toString() => 'AdbException(${failure.name}): $detail';
}

/// The captured result of a finished adb process.
final class AdbOutput {
  const AdbOutput({this.exitCode = 0, this.stdout = '', this.stderr = ''});

  final int exitCode;
  final String stdout;
  final String stderr;

  /// The most useful text to show when the command failed.
  String get message {
    final error = stderr.trim();
    return error.isNotEmpty ? error : stdout.trim();
  }
}

/// Runs adb. Arguments are passed to the process as a list, never through a
/// host shell.
abstract interface class AdbClient {
  /// Runs a command to completion. Set [announce] for user-initiated actions
  /// so that they appear in the command log. [onOutput] receives each piece
  /// of stdout as it is printed, for commands that show their progress.
  Future<AdbOutput> run(
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 30),
    bool announce = false,
    void Function(String text)? onOutput,
  });

  /// Streams the output lines of a long-running command. Cancelling the
  /// subscription kills the process.
  Stream<String> lines(List<String> arguments);

  /// Ends the running commands and stops adb's background server. Commands
  /// given afterwards fail, as any of them would start the server again.
  /// Never throws, so that it cannot keep the app from closing.
  Future<void> close();
}

/// Quotes [value] as one word for the shell on the Android device.
String shellQuote(String value) => "'${value.replaceAll("'", r"'\''")}'";

extension AdbClientCommands on AdbClient {
  /// Runs a command and returns stdout, throwing if adb reports failure.
  Future<String> output(
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 30),
    bool announce = false,
  }) async {
    final result = await run(arguments, timeout: timeout, announce: announce);
    if (result.exitCode != 0) {
      throw AdbException(AdbFailure.commandFailed, result.message);
    }
    return result.stdout;
  }

  /// Runs [command] in the device shell. Quote untrusted words with
  /// [shellQuote] before building the command.
  Future<String> shell(
    String serial,
    String command, {
    bool announce = false,
  }) => output(['-s', serial, 'shell', command], announce: announce);
}
