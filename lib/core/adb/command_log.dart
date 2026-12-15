import 'package:flutter/foundation.dart';

/// Remembers the most recent user-initiated adb command for display.
final class CommandLog extends ChangeNotifier {
  String? _last;

  String? get last => _last;

  void record(String command) {
    _last = command;
    notifyListeners();
  }
}
