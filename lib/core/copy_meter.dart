import 'dart:async';
import 'dart:math' as math;

import 'transfer.dart';

/// Samples the speed is averaged over.
const int _window = 4;

/// Runs [copy] and follows it by measuring its destination, since adb reports
/// no progress to another program. [total] is the size of the source and
/// [copied] that of the destination; either may answer null for "unknown".
Future<void> measureCopy({
  required Future<void> Function() copy,
  required Future<int?> Function() total,
  required Future<int?> Function() copied,
  required CopyListener onProgress,
  Duration interval = const Duration(seconds: 1),
}) async {
  final size = await total();
  onProgress(CopyStats(copied: 0, total: size));
  // Each sample is the timer tick it was taken on, and the bytes then.
  final samples = [(0, 0)];
  var isDone = false;
  var isMeasuring = false;

  Future<void> sample(int tick) async {
    isMeasuring = true;
    final found = await copied();
    isMeasuring = false;
    if (isDone || found == null) {
      return;
    }
    final bytes = size == null ? found : math.min(found, size);
    samples.add((tick, bytes));
    if (samples.length > _window) {
      samples.removeAt(0);
    }
    final (since, before) = samples.first;
    final seconds = (tick - since) * interval.inMilliseconds / 1000;
    onProgress(
      CopyStats(
        copied: bytes,
        total: size,
        bytesPerSecond: math.max(0, bytes - before) / seconds,
      ),
    );
  }

  final timer = Timer.periodic(interval, (timer) {
    // A slow measurement is waited for, not piled onto.
    if (!isMeasuring) {
      unawaited(sample(timer.tick));
    }
  });
  try {
    await copy();
  } finally {
    isDone = true;
    timer.cancel();
  }
}
