/// A snapshot of one device's hardware and software state. Any value may be
/// missing when the device does not report it.
final class DeviceInfo {
  const DeviceInfo({
    this.batteryLevel,
    this.isCharging = false,
    this.batteryCelsius,
    this.storageFreeKb,
    this.storageTotalKb,
    this.ramFreeKb,
    this.ramTotalKb,
    this.androidVersion,
    this.apiLevel,
    this.abi,
    this.resolution,
    this.density,
  });

  final int? batteryLevel;
  final bool isCharging;
  final double? batteryCelsius;
  final int? storageFreeKb;
  final int? storageTotalKb;

  /// Memory that apps can still use, including what can be reclaimed.
  final int? ramFreeKb;
  final int? ramTotalKb;
  final String? androidVersion;
  final String? apiLevel;
  final String? abi;

  /// The resolution in use, for example `1080x2400`.
  final String? resolution;

  /// The density in use, in dpi.
  final int? density;
}

/// One command typed into the quick shell, with what it printed.
final class ShellEntry {
  const ShellEntry({required this.command, required this.output});

  final String command;
  final String output;
}
