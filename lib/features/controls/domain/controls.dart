/// On/off device settings that adb can change.
enum DeviceSetting {
  darkTheme,
  layoutBounds,
  showTaps,
  stayAwake,
  noAnimations,
  batterySaver,
}

/// A port redirection between the computer and the device.
final class PortRule {
  const PortRule({
    required this.isReverse,
    required this.from,
    required this.to,
  });

  /// True for device → computer (`adb reverse`).
  final bool isReverse;

  /// The listening side, for example `tcp:8081`.
  final String from;
  final String to;
}

final RegExp _socket = RegExp(
  r'^(tcp:\d{1,5}|jdwp:\d+|local(abstract|reserved|filesystem)?:[\w./-]+)$',
);

/// Whether [value] is a socket specification adb accepts.
bool isValidSocket(String value) => _socket.hasMatch(value);
