import 'dart:async';

import 'package:adb_dashboard/core/adb/adb_client.dart';

/// Answers adb commands from [respond] and records them.
final class FakeAdbClient implements AdbClient {
  FakeAdbClient([this.respond = _empty]);

  AdbOutput Function(String command) respond;
  final List<String> commands = [];
  final List<StreamController<String>> streams = [];
  bool isClosed = false;

  static AdbOutput _empty(String command) => const AdbOutput();

  @override
  Future<AdbOutput> run(
    List<String> arguments, {
    Duration timeout = const Duration(seconds: 30),
    bool announce = false,
  }) async {
    final command = arguments.join(' ');
    commands.add(command);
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
