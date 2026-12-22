import 'package:file_selector/file_selector.dart' as selector;

/// Native open dialogs, behind an interface so that tests can fake them.
abstract interface class FileDialogs {
  Future<String?> pickFile({List<String> extensions});

  Future<List<String>> pickFiles({List<String> extensions});

  Future<String?> pickDirectory();
}

final class NativeFileDialogs implements FileDialogs {
  const NativeFileDialogs();

  @override
  Future<String?> pickFile({List<String> extensions = const []}) async {
    final file = await selector.openFile(
      acceptedTypeGroups: _types(extensions),
    );
    return file?.path;
  }

  @override
  Future<List<String>> pickFiles({List<String> extensions = const []}) async {
    final files = await selector.openFiles(
      acceptedTypeGroups: _types(extensions),
    );
    return [for (final file in files) file.path];
  }

  List<selector.XTypeGroup> _types(List<String> extensions) => [
    if (extensions.isNotEmpty)
      selector.XTypeGroup(label: 'files', extensions: extensions),
  ];

  @override
  Future<String?> pickDirectory() => selector.getDirectoryPath();
}
