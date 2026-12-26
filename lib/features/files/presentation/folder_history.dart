/// The folders visited, for going back and forward as in a web browser.
final class FolderHistory {
  FolderHistory(this._current);

  static const int _limit = 100;

  final List<String> _back = [];
  final List<String> _forward = [];
  String _current;

  String get current => _current;
  bool get canGoBack => _back.isNotEmpty;
  bool get canGoForward => _forward.isNotEmpty;

  void visit(String path) {
    if (path == _current) {
      return;
    }
    _back.add(_current);
    if (_back.length > _limit) {
      _back.removeAt(0);
    }
    _forward.clear();
    _current = path;
  }

  void goBack() => _step(_back, _forward);

  void goForward() => _step(_forward, _back);

  void _step(List<String> from, List<String> to) {
    if (from.isNotEmpty) {
      to.add(_current);
      _current = from.removeLast();
    }
  }
}
