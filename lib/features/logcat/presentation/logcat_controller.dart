import 'dart:async';
import 'dart:collection';

import '../../../core/adb/adb_client.dart';
import '../../../core/safe_change_notifier.dart';
import '../domain/log_entry.dart';

/// Streams one device's log into a bounded buffer. New lines are published in
/// batches so that a noisy device does not rebuild the UI per line.
final class LogcatController extends SafeChangeNotifier {
  LogcatController(
    this._adb,
    this.serial, {
    this.capacity = 5000,
    this.batchInterval = const Duration(milliseconds: 150),
  });

  final AdbClient _adb;
  final String serial;
  final int capacity;
  final Duration batchInterval;

  final ListQueue<LogEntry> _buffer = ListQueue();
  final List<LogEntry> _pending = [];
  List<LogEntry> _visible = const [];
  StreamSubscription<String>? _subscription;
  Timer? _timer;
  AdbException? _error;
  LogLevel _minLevel = LogLevel.verbose;
  String _query = '';
  bool _isPaused = false;
  bool _hasEnded = false;

  /// Buffered entries that match the filters, oldest first.
  List<LogEntry> get entries => _visible;
  AdbException? get error => _error;
  LogLevel get minLevel => _minLevel;
  bool get isPaused => _isPaused;

  /// True once adb stops sending, for example after a disconnect.
  bool get hasEnded => _hasEnded;

  void start() {
    unawaited(_subscription?.cancel());
    _hasEnded = false;
    _error = null;
    _subscription = _adb
        .lines(['-s', serial, 'logcat', '-v', 'threadtime', '-T', '500'])
        .listen(_receive, onError: _fail, onDone: _finish);
    notifyListeners();
  }

  void setPaused({required bool value}) {
    _isPaused = value;
    if (!value) {
      _flush();
    }
    notifyListeners();
  }

  void setMinLevel(LogLevel level) {
    _minLevel = level;
    _publish();
  }

  void search(String query) {
    _query = query.trim().toLowerCase();
    _publish();
  }

  void clear() {
    _buffer.clear();
    _pending.clear();
    _publish();
  }

  void _receive(String line) {
    _pending.add(parseLogLine(line));
    if (_pending.length > capacity) {
      _pending.removeAt(0);
    }
    if (!_isPaused) {
      _timer ??= Timer(batchInterval, _flush);
    }
  }

  void _flush() {
    _timer?.cancel();
    _timer = null;
    _buffer.addAll(_pending);
    _pending.clear();
    while (_buffer.length > capacity) {
      _buffer.removeFirst();
    }
    _publish();
  }

  void _publish() {
    _visible = List.unmodifiable(_buffer.where(_matches));
    notifyListeners();
  }

  bool _matches(LogEntry entry) =>
      entry.level.index >= _minLevel.index &&
      (_query.isEmpty ||
          entry.tag.toLowerCase().contains(_query) ||
          entry.message.toLowerCase().contains(_query));

  void _fail(Object error) {
    if (error is AdbException) {
      _error = error;
      notifyListeners();
    }
  }

  void _finish() {
    _hasEnded = true;
    _flush();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
