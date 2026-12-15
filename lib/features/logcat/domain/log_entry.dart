/// Priorities in increasing severity.
enum LogLevel {
  verbose('V'),
  debug('D'),
  info('I'),
  warning('W'),
  error('E'),
  fatal('F');

  const LogLevel(this.letter);

  final String letter;
}

final class LogEntry {
  const LogEntry({
    required this.message,
    this.time = '',
    this.pid,
    this.tag = '',
    this.level = LogLevel.info,
  });

  final String time;
  final int? pid;
  final String tag;
  final LogLevel level;
  final String message;
}

final RegExp _threadTime = RegExp(
  r'^(\d\d-\d\d \d\d:\d\d:\d\d\.\d{3})\s+(\d+)\s+\d+\s+([VDIWEFA])\s+'
  r'(.*?)\s*: (.*)$',
);

/// Parses one line of `logcat -v threadtime`. Other lines, such as buffer
/// separators, are kept as plain messages.
LogEntry parseLogLine(String line) {
  final match = _threadTime.firstMatch(line);
  if (match == null) {
    return LogEntry(message: line);
  }
  return LogEntry(
    time: match[1]!,
    pid: int.parse(match[2]!),
    level: LogLevel.values.firstWhere(
      (level) => level.letter == match[3],
      orElse: () => LogLevel.fatal,
    ),
    tag: match[4]!,
    message: match[5]!,
  );
}
