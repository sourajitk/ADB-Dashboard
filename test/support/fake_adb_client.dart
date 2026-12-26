import 'dart:async';

import 'package:adb_dashboard/core/adb/adb_client.dart';

/// Answers adb commands from [respond] and records them.
final class FakeAdbClient implements AdbClient {
  FakeAdbClient([this.respond = _empty]);

  AdbOutput Function(String command) respond;

  /// Keeps a command running until the future it gives completes.
  Future<void>? Function(String command)? hold;
  final List<String> commands = [];

  /// Where to send what a command prints while it runs, by command.
  final Map<String, void Function(String text)> outputs = {};
  final List<StreamController<String>> streams = [];
  bool isClosed = false;

  static AdbOutput _empty(String command) => const AdbOutput();

  @override
  Future<AdbOutput> run(
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 30),
    bool announce = false,
    void Function(String text)? onOutput,
  }) async {
    final command = arguments.join(' ');
    commands.add(command);
    if (onOutput != null) {
      outputs[command] = onOutput;
    }
    await hold?.call(command);
    return respond(command);
  }

  @override
  Future<void> close() async => isClosed = true;

  @override
  Stream<String> lines(List<String> arguments) {
    commands.add(arguments.join(' '));
    // The test owns and closes the controllers it inspects.
    // ignore: close_sinks
    final controller = StreamController<String>();
    streams.add(controller);
    return controller.stream;
  }
}
