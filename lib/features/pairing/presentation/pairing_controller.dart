import 'dart:async';
import 'dart:math';

import '../../../core/adb/adb_client.dart';
import '../../../core/safe_change_notifier.dart';
import '../../devices/data/device_repository.dart';

enum PairingStatus { idle, working, connected, pairedOnly, failed }

/// Drives QR, code and USB-to-Wi-Fi pairing for one dialog.
final class PairingController extends SafeChangeNotifier {
  PairingController(
    this._repository, {
    Random? random,
    this.pollInterval = const Duration(seconds: 1),
  }) : _random = random ?? Random.secure() {
    serviceName = 'adbdashboard-${_token(8)}';
    _password = _token(12);
  }

  static const String _alphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  final DeviceRepository _repository;
  final Random _random;
  final Duration pollInterval;

  /// The mDNS name the phone advertises after scanning the QR code.
  late final String serviceName;
  late final String _password;

  PairingStatus _status = PairingStatus.idle;
  AdbException? _error;
  String? _connectedAddress;
  String? _pairedHost;
  Timer? _timer;
  bool _polling = false;

  PairingStatus get status => _status;

  AdbException? get error => _error;

  /// The address the device is connected at, once [status] is
  /// [PairingStatus.connected].
  String? get connectedAddress => _connectedAddress;

  /// The device's address once it has paired, whether or not it connected.
  String? get pairedHost => _pairedHost;

  /// Forgets the last outcome, to pair another device.
  void reset() {
    _status = PairingStatus.idle;
    _error = null;
    _connectedAddress = null;
    _pairedHost = null;
    notifyListeners();
  }

  /// The payload Android's wireless debugging scanner understands.
  String get qrPayload => 'WIFI:T:ADB;S:$serviceName;P:$_password;;';

  void startQr() {
    _timer ??= Timer.periodic(pollInterval, (_) => unawaited(pollQr()));
  }

  void stopQr() {
    _timer?.cancel();
    _timer = null;
  }

  /// Pairs if the phone that scanned the code is now visible.
  Future<void> pollQr() async {
    if (_polling || _status == PairingStatus.working) {
      return;
    }
    _polling = true;
    try {
      final services = await _repository.services();
      final match = services
          .where((s) => s.isPairing && s.name == serviceName)
          .firstOrNull;
      if (match != null) {
        stopQr();
        await _pair(match.address, _password);
      }
    } on AdbException catch (error) {
      _fail(error);
    } finally {
      _polling = false;
    }
  }

  Future<void> pairWithCode(String address, String code) =>
      _pair(address, code);

  Future<void> switchToWifi(String serial) => _run(() async {
    final address = await _repository.switchToWifi(serial);
    _connectedAddress = address;
    _pairedHost = address.substring(0, address.lastIndexOf(':'));
    return PairingStatus.connected;
  });

  Future<void> _pair(String address, String code) => _run(() async {
    await _repository.pair(address, code);
    final host = address.substring(0, address.lastIndexOf(':'));
    _pairedHost = host;
    _connectedAddress = await _connectTo(host);
    return _connectedAddress == null
        ? PairingStatus.pairedOnly
        : PairingStatus.connected;
  });

  /// The connect port differs from the pairing port, so it is looked up.
  /// Returns the address connected to, or null if there was none.
  Future<String?> _connectTo(String host) async {
    for (var tries = 0; tries < 5 && !isDisposed; tries++) {
      try {
        final services = await _repository.services();
        final service = services
            .where((s) => s.isConnect && s.host == host)
            .firstOrNull;
        if (service != null) {
          await _repository.connect(service.address);
          return service.address;
        }
      } on AdbException {
        // Pairing already succeeded; retry, then report "paired only".
      }
      await Future<void>.delayed(pollInterval);
    }
    return null;
  }

  Future<void> _run(Future<PairingStatus> Function() action) async {
    if (_status == PairingStatus.working) {
      return;
    }
    _status = PairingStatus.working;
    _error = null;
    _connectedAddress = null;
    _pairedHost = null;
    notifyListeners();
    try {
      _status = await action();
      notifyListeners();
    } on AdbException catch (error) {
      _fail(error);
    }
  }

  void _fail(AdbException error) {
    _status = PairingStatus.failed;
    _error = error;
    notifyListeners();
  }

  String _token(int length) => List.generate(
    length,
    (_) => _alphabet[_random.nextInt(_alphabet.length)],
  ).join();

  @override
  void dispose() {
    stopQr();
    super.dispose();
  }
}
