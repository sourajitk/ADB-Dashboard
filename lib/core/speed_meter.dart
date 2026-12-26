import 'dart:math' as math;

/// Works out the speed of a copy from how many bytes it had at which time,
/// averaged over the last few samples so that it does not jump about.
final class SpeedMeter {
  /// Samples the speed is averaged over.
  static const int _window = 4;

  /// Less time than this says too little about the speed.
  static const Duration _shortest = Duration(milliseconds: 250);

  final List<({Duration at, int bytes})> _samples = [
    (at: Duration.zero, bytes: 0),
  ];

  /// Notes that [bytes] were copied [at] this time since the start. Returns
  /// the bytes per second, or null when it is too early to tell.
  double? add(Duration at, int bytes) {
    _samples.add((at: at, bytes: bytes));
    if (_samples.length > _window) {
      _samples.removeAt(0);
    }
    final since = _samples.first;
    final span = at - since.at;
    return span < _shortest
        ? null
        : math.max(0, bytes - since.bytes) /
              (span.inMicroseconds / Duration.microsecondsPerSecond);
  }
}
