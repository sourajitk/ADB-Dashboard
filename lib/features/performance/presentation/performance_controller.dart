import 'dart:async';

import '../../../core/adb/adb_client.dart';
import '../../../core/safe_change_notifier.dart';
import '../data/performance_repository.dart';
import '../domain/performance.dart';

/// Samples one device every few seconds while the page is open.
final class PerformanceController extends SafeChangeNotifier {
  PerformanceController(
    this._repository,
    this.serial, {
    this.interval = const Duration(seconds: 2),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const int capacity = 30;

  final PerformanceRepository _repository;
  final String serial;
  final Duration interval;
  final DateTime Function() _clock;

  List<PerfSample> _samples = const [];
  List<ProcessUsage> _processes = const [];
  String? _package;
  AdbException? _error;
  Timer? _timer;
  CpuTimes? _lastCpu;
  int? _lastFrames;
  DateTime? _lastTime;
  bool _isSampling = false;

  /// Oldest first, at most [capacity].
  List<PerfSample> get samples => _samples;
  List<ProcessUsage> get processes => _processes;

  /// The app on screen, whose memory and frames are measured.
  String? get package => _package;
  AdbException? get error => _error;
  bool get isPaused => _timer == null;

  void start() {
    _timer ??= Timer.periodic(interval, (_) => unawaited(sample()));
    unawaited(sample());
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    // Deltas across a pause would be averages over the whole gap.
    _lastCpu = null;
    _lastFrames = null;
    notifyListeners();
  }

  /// Takes one sample. Does nothing while the previous one is still running.
  Future<void> sample() async {
    if (_isSampling) {
      return;
    }
    _isSampling = true;
    try {
      final package = await _repository.foregroundPackage(serial);
      if (package != _package) {
        _package = package;
        _lastFrames = null;
      }
      final reading = await _repository.reading(serial, package);
      _processes = List.unmodifiable(await _repository.processes(serial));
      _add(reading);
      _error = null;
    } on AdbException catch (error) {
      _error = error;
    } finally {
      _isSampling = false;
    }
    notifyListeners();
  }

  void _add(PerfReading reading) {
    final now = _clock();
    final sample = PerfSample(
      cpuPercent: switch ((reading.cpu, _lastCpu)) {
        (final current?, final earlier?) => current.busyPercentSince(earlier),
        _ => null,
      },
      memoryMb: switch (reading.memoryKb) {
        final kb? => kb / 1024,
        null => null,
      },
      framesPerSecond: _framesPerSecond(reading.frames, now),
    );
    _lastCpu = reading.cpu;
    _lastFrames = reading.frames;
    _lastTime = now;
    final kept = _samples.length >= capacity ? _samples.skip(1) : _samples;
    _samples = List.unmodifiable([...kept, sample]);
  }

  double? _framesPerSecond(int? frames, DateTime now) {
    final earlier = _lastFrames;
    final since = _lastTime;
    if (frames == null || earlier == null || since == null) {
      return null;
    }
    final seconds = now.difference(since).inMilliseconds / 1000;
    final drawn = frames - earlier;
    // The counter restarts when the app does.
    return seconds <= 0 || drawn < 0 ? null : drawn / seconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
