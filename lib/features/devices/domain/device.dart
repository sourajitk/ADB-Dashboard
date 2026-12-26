enum DeviceState {
  online,
  unauthorized,
  offline,
  noPermissions,
  recovery,
  sideload,
  other,
}

enum DeviceLink { usb, wifi, emulator }

/// A device as reported by `adb devices -l`.
final class Device {
  const Device({
    required this.serial,
    required this.state,
    this.model,
    this.androidVersion,
    this.apiLevel,
    this.hardwareSerial,
    this.isTablet = false,
  });

  /// The name wireless debugging advertises: `adb-<serial>-<random>`.
  static final RegExp _wirelessName = RegExp(r'^adb-(.+)-[^-]+\._adb-tls');

  /// What adb calls the device, and what `-s` takes. For a wireless device
  /// this is an address or a discovery name, not the serial number.
  final String serial;
  final DeviceState state;
  final String? model;
  final String? androidVersion;
  final String? apiLevel;

  /// `ro.serialno`, once the device has answered.
  final String? hardwareSerial;

  /// Whether Android calls it a tablet, once the device has answered.
  final bool isTablet;

  /// The serial number to show. Emulators keep their adb name, which tells
  /// them apart better than the value they report.
  String get serialNumber => link == DeviceLink.emulator
      ? serial
      : hardwareSerial ?? _wirelessName.firstMatch(serial)?[1] ?? serial;

  String get name => model ?? serialNumber;

  bool get isOnline => state == DeviceState.online;

  DeviceLink get link {
    if (serial.startsWith('emulator-')) {
      return DeviceLink.emulator;
    }
    final isNetwork =
        serial.contains('._adb-tls') || RegExp(r':\d+$').hasMatch(serial);
    return isNetwork ? DeviceLink.wifi : DeviceLink.usb;
  }

  Device withDetails({
    String? androidVersion,
    String? apiLevel,
    String? hardwareSerial,
    bool isTablet = false,
  }) => Device(
    serial: serial,
    state: state,
    model: model,
    androidVersion: androidVersion,
    apiLevel: apiLevel,
    hardwareSerial: hardwareSerial,
    isTablet: isTablet,
  );

  @override
  bool operator ==(Object other) =>
      other is Device &&
      other.serial == serial &&
      other.state == state &&
      other.model == model &&
      other.androidVersion == androidVersion &&
      other.apiLevel == apiLevel &&
      other.hardwareSerial == hardwareSerial &&
      other.isTablet == isTablet;

  @override
  int get hashCode => Object.hash(
    serial,
    state,
    model,
    androidVersion,
    apiLevel,
    hardwareSerial,
    isTablet,
  );
}
