import '../../../core/adb/adb_client.dart';
import '../domain/performance.dart';

final RegExp _resumed = RegExp(
  r'ResumedActivity[:=]\s*ActivityRecord\{\S+ u\d+ ([A-Za-z0-9_.]+)/',
);
final RegExp _memory = RegExp(r'TOTAL PSS:\s+(\d+)');
final RegExp _frames = RegExp(r'Total frames rendered: (\d+)');
final RegExp _process = RegExp(r'^\s*(\d+)\s+([\d.]+)\s+(\S+)\s+(.+)$');

/// Package of the app on screen, from `dumpsys activity activities`.
String? parseForegroundPackage(String output) =>
    _resumed.firstMatch(output)?[1];

/// The aggregate `cpu` line of `/proc/stat`.
CpuTimes? parseCpuTimes(String output) {
  final line = RegExp(r'^cpu\s+([\d ]+)', multiLine: true).firstMatch(output);
  if (line == null) {
    return null;
  }
  final fields = line[1]!.trim().split(RegExp(r'\s+')).map(int.parse).toList();
  if (fields.length < 5) {
    return null;
  }
  // user nice system idle iowait irq softirq steal; guest time is already
  // part of user time.
  final total = fields.take(8).fold(0, (sum, value) => sum + value);
  return CpuTimes(total: total, idle: fields[3] + fields[4]);
}

/// Rows of `top -o PID,%CPU,RES,NAME`.
List<ProcessUsage> parseProcesses(String output) => [
  for (final line in output.split('\n'))
    if (_process.firstMatch(line.trimRight()) case final match?)
      ProcessUsage(
        pid: int.parse(match[1]!),
        cpuPercent: double.parse(match[2]!),
        memory: match[3]!,
        name: match[4]!,
      ),
];

/// Raw counters read in one pass.
typedef PerfReading = ({CpuTimes? cpu, int? memoryKb, int? frames});

final class PerformanceRepository {
  const PerformanceRepository(this._adb);

  final AdbClient _adb;

  Future<String?> foregroundPackage(String serial) async =>
      parseForegroundPackage(
        await _adb.shell(serial, 'dumpsys activity activities'),
      );

  /// [package] comes from [parseForegroundPackage], whose pattern only admits
  /// characters that are safe in the device shell.
  Future<PerfReading> reading(String serial, String? package) async {
    final output = await _adb.shell(
      serial,
      [
        'head -1 /proc/stat',
        if (package != null) ...[
          "dumpsys meminfo $package | grep 'TOTAL PSS'",
          "dumpsys gfxinfo $package | grep 'Total frames'",
        ],
        // A missing app makes grep fail, which is not an error here.
        'true',
      ].join('; '),
    );
    final memory = _memory.firstMatch(output)?[1];
    final frames = _frames.firstMatch(output)?[1];
    return (
      cpu: parseCpuTimes(output),
      memoryKb: memory == null ? null : int.parse(memory),
      frames: frames == null ? null : int.parse(frames),
    );
  }

  /// The busiest processes, leaving out the `top` that measures them.
  Future<List<ProcessUsage>> processes(String serial) async {
    // Some devices ignore `-m`, so the list is cut here too.
    final output = await _adb.shell(
      serial,
      'top -b -n 1 -q -m 9 -s 2 -o PID,%CPU,RES,NAME',
    );
    return parseProcesses(output)
        .where((process) => process.name != 'top')
        .take(8)
        .toList();
  }
}
