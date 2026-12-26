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

  /// How long each step of closing may hold up the app's exit.
  static const Duration _closeTimeout = Duration(seconds: 3);

  final Set<Process> _running = {};
  final Set<Future<Process>> _starting = {};
  Future<void>? _closing;

  @override
  Future<AdbOutput> run(
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 30),
    bool announce = false,
    void Function(String text)? onOutput,
  }) async {
    if (announce) {
      onCommand?.call(describeCommand(arguments));
    }
    final process = await _start(arguments);
    final stdout = process.stdout.transform(_decoder).map((text) {
      onOutput?.call(text);
      return text;
    }).join();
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

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    // One that is still being launched could otherwise start the server
    // again after it has been stopped.
    for (final launch in [..._starting]) {
      try {
        _running.add(await launch);
      } on ProcessException {
        // It never ran.
      }
    }
    final running = [..._running];
    for (final process in running) {
      process.kill();
    }
    try {
      await Future.wait([for (final process in running) process.exitCode])
          .timeout(_closeTimeout);
    } on TimeoutException {
      // Stopping the server ends whatever is still connected to it.
    }
    await _stopServer();
  }

  Future<void> _stopServer() async {
    final path = executable();
    if (path == null) {
      return;
    }
    try {
      final process = await Process.start(path, ['kill-server']);
      process.stdout.drain<void>().ignore();
      process.stderr.drain<void>().ignore();
      await process.exitCode.timeout(_closeTimeout);
    } on ProcessException {
      // This adb cannot run, so it has no server to stop.
    } on TimeoutException {
      // The app must still close; the server is left as it is.
    }
  }

  Future<Process> _start(List<String> arguments) async {
    final path = executable();
    if (path == null) {
      throw const AdbException(AdbFailure.notFound);
    }
    _checkOpen();
    final launch = Process.start(path, arguments);
    _starting.add(launch);
    try {
      final process = await launch;
      _checkOpen();
      _running.add(process);
      unawaited(process.exitCode.whenComplete(() => _running.remove(process)));
      return process;
    } on ProcessException catch (error) {
      throw AdbException(AdbFailure.notFound, error.message);
    } finally {
      _starting.remove(launch);
    }
  }

  void _checkOpen() {
    if (_closing != null) {
      throw const AdbException(AdbFailure.commandFailed, 'adb is closing');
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
