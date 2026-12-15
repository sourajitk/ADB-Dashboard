/// Cumulative processor time since boot, from `/proc/stat`.
final class CpuTimes {
  const CpuTimes({required this.total, required this.idle});

  final int total;
  final int idle;

  /// Percentage of time spent busy since [earlier].
  double? busyPercentSince(CpuTimes earlier) {
    final elapsed = total - earlier.total;
    if (elapsed <= 0) {
      return null;
    }
    final busy = elapsed - (idle - earlier.idle);
    return (busy * 100 / elapsed).clamp(0, 100).toDouble();
  }
}

/// One point in time. A value is null when it could not be measured.
final class PerfSample {
  const PerfSample({this.cpuPercent, this.memoryMb, this.framesPerSecond});

  final double? cpuPercent;
  final double? memoryMb;
  final double? framesPerSecond;
}

final class ProcessUsage {
  const ProcessUsage({
    required this.pid,
    required this.name,
    required this.cpuPercent,
    required this.memory,
  });

  final int pid;
  final String name;
  final double cpuPercent;

  /// Resident memory as `top` prints it, for example `327M`.
  final String memory;
}
