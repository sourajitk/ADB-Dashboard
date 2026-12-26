import 'dart:math' as math;

import '../../../core/safe_change_notifier.dart';
import '../domain/file_sort.dart';
import '../domain/remote_entry.dart';
import 'files_controller.dart';

/// How the folder of a [FilesController] is shown: its order, what is
/// filtered out and what is ticked.
final class FileListing extends SafeChangeNotifier {
  FileListing(this._files) : _path = _files.path {
    _files.addListener(_follow);
    _arrange();
  }

  final FilesController _files;
  String _path;
  FileSort _sort = const FileSort();
  String _query = '';
  bool _showHidden = true;
  Set<String> _selected = const {};
  String? _anchor;
  List<RemoteEntry> _visible = const [];

  /// The entries to show, in order.
  List<RemoteEntry> get visible => _visible;
  FileSort get sort => _sort;
  bool get showHidden => _showHidden;
  bool get isFiltered => _query.isNotEmpty;

  /// The ticked entries, in the order shown. Those filtered out are left out
  /// until they are shown again, so that nothing unseen is ever deleted.
  List<RemoteEntry> get selection => [
    for (final entry in _visible)
      if (_selected.contains(entry.name)) entry,
  ];

  bool isSelected(RemoteEntry entry) => _selected.contains(entry.name);

  void sortBy(FileSortKey key) {
    _sort = _sort.choose(key);
    _publish();
  }

  void search(String query) {
    _query = query.trim().toLowerCase();
    _publish();
  }

  void toggleHidden() {
    _showHidden = !_showHidden;
    _publish();
  }

  void toggle(RemoteEntry entry) {
    _selected = isSelected(entry)
        ? _selected.difference({entry.name})
        : {..._selected, entry.name};
    _anchor = entry.name;
    notifyListeners();
  }

  /// Ticks everything from the entry ticked last up to [entry].
  void selectTo(RemoteEntry entry) {
    final from = _visible.indexWhere((other) => other.name == _anchor);
    final to = _visible.indexOf(entry);
    if (from < 0 || to < 0) {
      toggle(entry);
      return;
    }
    final range = _visible.getRange(math.min(from, to), math.max(from, to) + 1);
    _selected = {..._selected, for (final other in range) other.name};
    notifyListeners();
  }

  void selectAll() {
    // The folders of apps are only there to be opened.
    _selected = {
      for (final entry in _visible)
        if (!entry.isApp) entry.name,
    };
    notifyListeners();
  }

  void clearSelection() {
    _selected = const {};
    _anchor = null;
    notifyListeners();
  }

  /// Starts afresh in another folder, and forgets entries that are gone.
  void _follow() {
    if (_files.path != _path) {
      _path = _files.path;
      _query = '';
      _selected = const {};
      _anchor = null;
    }
    _publish();
  }

  void _publish() {
    _arrange();
    notifyListeners();
  }

  void _arrange() {
    _visible = List.unmodifiable(_sort.apply(_files.entries.where(_matches)));
    final present = {for (final entry in _files.entries) entry.name};
    _selected = _selected.intersection(present);
  }

  bool _matches(RemoteEntry entry) =>
      (_showHidden || !entry.name.startsWith('.')) &&
      (_query.isEmpty || entry.name.toLowerCase().contains(_query));

  @override
  void dispose() {
    _files.removeListener(_follow);
    super.dispose();
  }
}
