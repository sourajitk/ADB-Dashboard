import 'remote_entry.dart';

enum FileSortKey { name, size, modified }

/// The order of a folder's contents. Folders always come before files.
final class FileSort {
  const FileSort({this.key = FileSortKey.name, this.isAscending = true});

  final FileSortKey key;
  final bool isAscending;

  /// Choosing the column in use again turns its order around.
  FileSort choose(FileSortKey chosen) =>
      FileSort(key: chosen, isAscending: chosen != key || !isAscending);

  List<RemoteEntry> apply(Iterable<RemoteEntry> entries) =>
      [...entries]..sort(_compare);

  int _compare(RemoteEntry a, RemoteEntry b) {
    if (a.isDirectory != b.isDirectory) {
      return a.isDirectory ? -1 : 1;
    }
    final order = switch (key) {
      FileSortKey.name => _byName(a, b),
      // The size reported for a folder is not that of its contents.
      FileSortKey.size => a.isDirectory ? 0 : a.size.compareTo(b.size),
      // `yyyy-MM-dd HH:mm` sorts by time as it is.
      FileSortKey.modified => a.modified.compareTo(b.modified),
    };
    final directed = isAscending ? order : -order;
    return directed != 0 ? directed : _byName(a, b);
  }

  int _byName(RemoteEntry a, RemoteEntry b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());
}
