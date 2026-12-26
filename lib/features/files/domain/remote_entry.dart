/// One item in a directory on the device.
final class RemoteEntry {
  const RemoteEntry({
    required this.name,
    required this.permissions,
    required this.size,
    required this.modified,
  }) : isApp = false;

  /// The private folder of a debuggable app, which no listing describes.
  const RemoteEntry.app(this.name)
    : permissions = '',
      size = 0,
      modified = '',
      isApp = true;

  final bool isApp;

  final String name;

  /// As printed by `ls -l`, for example `drwxrwx---`.
  final String permissions;
  final int size;

  /// `yyyy-MM-dd HH:mm` in the device's time zone.
  final String modified;

  bool get isDirectory => isApp || permissions.startsWith('d');

  bool get isLink => permissions.startsWith('l');

  /// Links are offered for browsing because they often point to folders.
  bool get isBrowsable => isDirectory || isLink;
}

String joinRemote(String directory, String name) =>
    directory == '/' ? '/$name' : '$directory/$name';

String parentOfRemote(String path) {
  final cut = path.lastIndexOf('/');
  return cut <= 0 ? '/' : path.substring(0, cut);
}

/// Whether [name] can be used for a new file or folder.
bool isValidRemoteName(String name) =>
    name.isNotEmpty && name != '.' && name != '..' && !name.contains('/');

/// The last part of [path].
String nameOfRemote(String path) => path.substring(path.lastIndexOf('/') + 1);

/// Whether [name] is among [taken]. Shared storage takes "A" and "a" for the
/// same name, so letter case does not tell names apart.
bool isNameTaken(String name, Iterable<String> taken) {
  final lowered = name.toLowerCase();
  return taken.any((other) => other.toLowerCase() == lowered);
}

/// [name], or if that is [taken], "name (1).txt" or the next one free.
String freeName(String name, Iterable<String> taken) {
  if (!isNameTaken(name, taken)) {
    return name;
  }
  // A dot at the start marks a hidden file, not an extension.
  final dot = name.lastIndexOf('.');
  final stem = dot > 0 ? name.substring(0, dot) : name;
  final extension = dot > 0 ? name.substring(dot) : '';
  for (var number = 1; ; number++) {
    final candidate = '$stem ($number)$extension';
    if (!isNameTaken(candidate, taken)) {
      return candidate;
    }
  }
}
