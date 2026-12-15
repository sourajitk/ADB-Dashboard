/// Battery fields from `dumpsys battery`.
({int? level, bool isCharging, double? celsius}) parseBattery(String output) {
  int? field(String name) {
    final match = RegExp(
      '^\\s*$name: (\\d+)',
      multiLine: true,
    ).firstMatch(output);
    return match == null ? null : int.parse(match[1]!);
  }

  // 2 is "charging" and 5 is "full".
  final status = field('status');
  final tenths = field('temperature');
  return (
    level: field('level'),
    isCharging: status == 2 || status == 5,
    celsius: tenths == null ? null : tenths / 10,
  );
}

/// Sizes in KiB from `df -k <path>`.
({int? freeKb, int? totalKb}) parseStorage(String output) {
  final match = RegExp(r'(\d+)\s+\d+\s+(\d+)\s+\d+%').firstMatch(output);
  return (
    freeKb: match == null ? null : int.parse(match[2]!),
    totalKb: match == null ? null : int.parse(match[1]!),
  );
}

/// Sizes in KiB from `/proc/meminfo`. `MemAvailable` is used rather than
/// `MemFree`, which stays near zero because Android fills idle RAM with cache.
({int? freeKb, int? totalKb}) parseMemory(String output) {
  int? field(String name) {
    final match = RegExp(
      '^$name:\\s+(\\d+) kB',
      multiLine: true,
    ).firstMatch(output);
    return match == null ? null : int.parse(match[1]!);
  }

  return (freeKb: field('MemAvailable'), totalKb: field('MemTotal'));
}

/// The value in use from `wm size` or `wm density`: the override if there is
/// one, else the physical value.
String? parseWindowManager(String output) {
  String? value(String kind) =>
      RegExp('$kind \\w+: (\\S+)').firstMatch(output)?[1];
  return value('Override') ?? value('Physical');
}
