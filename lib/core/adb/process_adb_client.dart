import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'adb_client.dart';

/// [AdbClient] backed by the adb executable on this computer.
final class ProcessAdbClient implements AdbClient {
  ProcessAdbClient({required this.executable, this.onCommand});

  /// Returns the adb path to use, or null when none has been found.
  final String? Function() executable;

  /// Receives the text of announced commands.
  final void Function(String command)? onCommand;

  static const Utf8Decoder _decoder = Utf8Decoder(allowMalformed: true);

  @override
  Future<AdbOutput> run(
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 30),
    bool announce = false,
  }) async {
    if (announce) {
      onCommand?.call(describeCommand(arguments));
    }
    final process = await _start(arguments);
    final stdout = process.stdout.transform(_decoder).join();
    final stderr = process.stderr.transform(_decoder).join();
    try {
      final exitCode = await process.exitCode.timeout(timeout);
      return AdbOutput(
        exitCode: exitCode,
        stdout: await stdout,
        stderr: await stderr,
      );
    } on TimeoutException {
      process.kill();
      stdout.ignore();
      stderr.ignore();
      throw const AdbException(AdbFailure.timedOut);
    }
  }

  @override
  Stream<String> lines(List<String> arguments) {
    Process? process;
    var cancelled = false;
    late final StreamController<String> controller;

    Future<void> start() async {
      try {
        final started = await _start(arguments);
        if (cancelled) {
          started.kill();
          return;
        }
        process = started;
        started.stderr.drain<void>().ignore();
        await controller.addStream(
          started.stdout.transform(_decoder).transform(const LineSplitter()),
        );
      } on AdbException catch (error, stackTrace) {
        controller.addError(error, stackTrace);
      }
      if (!cancelled) {
        await controller.close();
      }
    }

    controller = StreamController<String>(
      onListen: () => unawaited(start()),
      onCancel: () {
        cancelled = true;
        process?.kill();
      },
    );
    return controller.stream;
  }

  Future<Process> _start(List<String> arguments) async {
    final path = executable();
    if (path == null) {
      throw const AdbException(AdbFailure.notFound);
    }
    try {
      return await Process.start(path, arguments);
    } on ProcessException catch (error) {
      throw AdbException(AdbFailure.notFound, error.message);
    }
  }
}

/// Formats a command for display, hiding the one-time pairing code.
String describeCommand(List<String> arguments) {
  final shown = [...arguments];
  final pair = shown.indexOf('pair');
  if (pair >= 0 && shown.length > pair + 2) {
    shown[pair + 2] = '••••••';
  }
  return 'adb ${shown.join(' ')}';
}
