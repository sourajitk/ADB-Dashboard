import 'package:file_selector/file_selector.dart' as selector;

/// Native open dialogs, behind an interface so that tests can fake them.
abstract interface class FileDialogs {
  Future<String?> pickFile({List<String> extensions});

  Future<List<String>> pickFiles();

  Future<String?> pickDirectory();
}

final class NativeFileDialogs implements FileDialogs {
  const NativeFileDialogs();

  @override
  Future<String?> pickFile({List<String> extensions = const []}) async {
    final file = await selector.openFile(
      acceptedTypeGroups: [
        if (extensions.isNotEmpty)
          selector.XTypeGroup(label: 'files', extensions: extensions),
      ],
    );
    return file?.path;
  }

  @override
  Future<List<String>> pickFiles() async => [
    for (final file in await selector.openFiles()) file.path,
  ];

  @override
  Future<String?> pickDirectory() => selector.getDirectoryPath();
}
