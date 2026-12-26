import 'speed_meter.dart';
import 'transfer.dart';

/// Follows a transfer that counts its own bytes, often many times a second,
/// and passes that on at a pace that can be read, with the speed.
final class CopyReporter {
  CopyReporter(
    this._onProgress, {
    this.interval = const Duration(milliseconds: 500),
    this.isEstimate = false,
    Duration Function()? elapsed,
  }) : _elapsed = elapsed ?? _stopwatch();

  final CopyListener _onProgress;

  /// The least time between two reports.
  final Duration interval;

  /// See [CopyStats.isEstimate].
  final bool isEstimate;
  final Duration Function() _elapsed;
  final SpeedMeter _speed = SpeedMeter();
  Duration? _reportedAt;

  static Duration Function() _stopwatch() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  void add(int copied, int? total) {
    final now = _elapsed();
    final reportedAt = _reportedAt;
    final isTooSoon = reportedAt != null && now - reportedAt < interval;
    // The end is always told, or the last report would stay below 100%.
    if (isTooSoon && copied != total) {
      return;
    }
    _reportedAt = now;
    _onProgress(
      CopyStats(
        copied: copied,
        total: total,
        bytesPerSecond: _speed.add(now, copied),
        isEstimate: isEstimate,
      ),
    );
  }
}
