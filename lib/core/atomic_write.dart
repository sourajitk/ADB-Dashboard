import 'dart:io';

/// Writes [file] in one step: anyone reading it sees the old contents or all
/// of the new ones, even if the app is closed halfway.
Future<void> writeAtomically(File file, List<int> bytes) async {
  await file.parent.create(recursive: true);
  final partial = File(
    '${file.path}.${DateTime.now().microsecondsSinceEpoch}.partial',
  );
  try {
    await partial.writeAsBytes(bytes, flush: true);
    await partial.rename(file.path);
  } on FileSystemException {
    if (partial.existsSync()) {
      await partial.delete();
    }
    rethrow;
  }
}
