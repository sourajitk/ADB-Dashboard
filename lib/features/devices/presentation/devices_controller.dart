import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../../../shared/file_name.dart';
import '../data/device_repository.dart';
import '../domain/device.dart';
import '../domain/mdns_service.dart';

/// An update package on its way to a device.
typedef Sideload = ({String deviceName, Transfer transfer});

/// Owns the live device list and the currently selected device.
final class DevicesController extends SafeChangeNotifier {
  DevicesController(
    this._repository, {
    this.pollInterval = const Duration(seconds: 3),
    this.discoveryTime = const Duration(seconds: 8),
  });

  final DeviceRepository _repository;
  final Duration pollInterval;

  /// How long a fresh start waits for devices to turn up, as adb finds those
  /// on the network a while after it starts, before saying there are none.
  final Duration discoveryTime;

  List<Device> _devices = const [];
  List<MdnsService> _nearby = const [];
  AdbException? _error;
  String? _selectedSerial;
  bool _hasLoaded = false;
  bool _isSearching = false;
  Map<String, Sideload> _sideloads = const {};
  Timer? _timer;
  Timer? _searchTimer;
  Future<void>? _refreshing;

  List<Device> get devices => _devices;

  /// Services on the network that are not connected yet.
  List<MdnsService> get nearby => _nearby;

  /// The update packages being sent, by the device's serial.
  Map<String, Sideload> get sideloads => _sideloads;

  AdbException? get error => _error;

  bool get hasLoaded => _hasLoaded;

  /// True from the start until a device turns up or [discoveryTime] passes,
  /// during which an empty list means "not yet" and not "none".
  bool get isSearching => _isSearching;

  /// The device that the per-device pages act on: the chosen one while it is
  /// online, otherwise the first online device.
  Device? get selected {
    final online = _devices.where((device) => device.isOnline);
    return online.where((d) => d.serial == _selectedSerial).firstOrNull ??
        online.firstOrNull;
  }

  void select(String serial) {
    _selectedSerial = serial;
    notifyListeners();
  }

  void start() {
    if (_timer == null) {
      _isSearching = true;
      _searchTimer = Timer(discoveryTime, _stopSearching);
    }
    _timer ??= Timer.periodic(pollInterval, (_) => unawaited(refresh()));
    unawaited(refresh());
  }

  void _stopSearching() {
    _searchTimer?.cancel();
    if (_isSearching) {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Reloads the list. Calls made while a reload runs share its result.
  Future<void> refresh() =>
      _refreshing ??= _load().whenComplete(() => _refreshing = null);

  Future<AdbException?> connect(String address) =>
      _act(() => _repository.connect(address));

  Future<AdbException?> disconnect(Device device) =>
      _act(() => _repository.disconnect(device.serial));

  Future<AdbException?> switchToWifi(Device device) =>
      _act(() => _repository.switchToWifi(device.serial));

  Future<AdbException?> reboot(Device device) =>
      _act(() => _repository.reboot(device.serial));

  Future<AdbException?> sideload(Device device, String path) async {
    final Device(:serial, :name) = device;
    final sending = Transfer(fileName(path));
    void show(Transfer transfer) {
      _sideloads = {
        ..._sideloads,
        serial: (deviceName: name, transfer: transfer),
      };
      notifyListeners();
    }

    show(sending);
    final error = await _act(
      () => _repository.sideload(
        serial,
        path,
        onProgress: (stats) => show(sending.withStats(stats)),
      ),
    );
    _sideloads = {..._sideloads}..remove(serial);
    notifyListeners();
    return error;
  }

  Future<AdbException?> restartServer() => _act(_repository.restartServer);

  Future<AdbException?> _act(Future<void> Function() action) async {
    final error = await attempt(action);
    await refresh();
    return error;
  }

  /// Listeners are told only about real changes, so that the three-second
  /// poll does not rebuild pages for nothing.
  Future<void> _load() async {
    var devices = const <Device>[];
    var nearby = const <MdnsService>[];
    AdbException? failure;
    try {
      devices = await _repository.devices();
      nearby = _notConnected(await _services(), devices);
    } on AdbException catch (error) {
      failure = error;
    }
    final isUnchanged =
        _hasLoaded &&
        listEquals(devices, _devices) &&
        listEquals(nearby, _nearby) &&
        failure?.toString() == _error?.toString();
    if (isUnchanged) {
      return;
    }
    _devices = List.unmodifiable(devices);
    _nearby = List.unmodifiable(nearby);
    _error = failure;
    _hasLoaded = true;
    if (devices.isNotEmpty || nearby.isNotEmpty || failure != null) {
      _isSearching = false;
    }
    notifyListeners();
  }

  Future<List<MdnsService>> _services() async {
    try {
      return await _repository.services();
    } on AdbException {
      // Discovery is a convenience; some adb builds and networks lack it.
      return const [];
    }
  }

  List<MdnsService> _notConnected(
    List<MdnsService> services,
    List<Device> devices,
  ) => [
    for (final service in services)
      if ((service.isConnect || service.isPairing) &&
          !devices.any(
            (device) =>
                device.serial.startsWith('${service.host}:') ||
                device.serial.startsWith('${service.name}.'),
          ))
        service,
  ];

  @override
  void dispose() {
    _timer?.cancel();
    _searchTimer?.cancel();
    super.dispose();
  }
}
