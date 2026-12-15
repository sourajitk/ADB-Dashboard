/// One step of the way to a folder: what to call it and where it leads.
typedef Crumb = ({String label, String path});

/// The folders that are shown as one first step, not split into their parts.
const List<String> _bases = ['/sdcard', '/data/data'];

/// The steps to [path], from internal storage, app data or else the root.
List<Crumb> breadcrumbs(String path) {
  final base = _bases.firstWhere((b) => isWithin(path, b), orElse: () => '/');
  final crumbs = [(label: base, path: base)];
  var current = base == '/' ? '' : base;
  for (final part in path.substring(base.length).split('/')) {
    if (part.isNotEmpty) {
      current = '$current/$part';
      crumbs.add((label: part, path: current));
    }
  }
  return crumbs;
}

/// Whether [path] is [folder] or something inside it.
bool isWithin(String path, String folder) =>
    path == folder || path.startsWith('$folder/');
