import 'locations.dart';
import 'remote_entry.dart';

/// Files and folders that wait to be pasted into another folder.
final class FileClipboard {
  const FileClipboard({
    required this.folder,
    required this.entries,
    required this.isMove,
  });

  /// Where the entries were when they were copied or cut.
  final String folder;
  final List<RemoteEntry> entries;

  /// Whether pasting takes the entries away from [folder].
  final bool isMove;

  /// Whether pasting into [destination] makes sense: a folder cannot go
  /// inside itself, nor can anything move to where it already is.
  bool fits(String destination) =>
      !(isMove && destination == folder) &&
      !entries.any(
        (entry) =>
            entry.isDirectory &&
            isWithin(destination, joinRemote(folder, entry.name)),
      );
}
