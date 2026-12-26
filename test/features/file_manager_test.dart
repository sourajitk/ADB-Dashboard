import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/files/data/file_arranger.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:adb_dashboard/features/files/domain/file_clipboard.dart';
import 'package:adb_dashboard/features/files/domain/file_sort.dart';
import 'package:adb_dashboard/features/files/domain/remote_entry.dart';
import 'package:adb_dashboard/features/files/presentation/file_listing.dart';
import 'package:adb_dashboard/features/files/presentation/files_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_adb_client.dart';

const _listing =
    'drwxrwx--- 2 root root 3452 2026-12-14 11:02 Camera\n'
    '-rw-rw---- 1 root root 300 2026-12-10 12:04 b.txt\n'
    '-rw-rw---- 1 root root 100 2026-12-12 12:04 A.txt\n'
    '-rw-rw---- 1 root root 200 2026-12-11 12:04 .hidden';

AdbOutput _device(String command) =>
    AdbOutput(stdout: command.contains('ls -lA') ? _listing : '');

typedef _Setup = ({FakeAdbClient adb, FilesController files, FileListing list});

Future<_Setup> _open([AdbOutput Function(String) respond = _device]) async {
  final adb = FakeAdbClient(respond);
  final repository = FileRepository(adb, localSize: (_) async => 1);
  final files = FilesController(
    repository,
    's1',
    arranger: FileArranger(adb, repository),
    debuggableApps: () async => const [],
  );
  final list = FileListing(files);
  addTearDown(files.dispose);
  addTearDown(list.dispose);
  await files.reload();
  return (adb: adb, files: files, list: list);
}

/// The commands that change something, without `-s s1 shell`.
List<String> _changes(FakeAdbClient adb) => [
  for (final command in adb.commands)
    if (!command.contains('ls -lA') && !command.contains(' find '))
      command.replaceFirst('-s s1 shell ', ''),
];

RemoteEntry _entry(_Setup setup, String name) =>
    setup.files.entries.firstWhere((entry) => entry.name == name);

List<String> _names(Iterable<RemoteEntry> entries) => [
  for (final entry in entries) entry.name,
];

void main() {
  group('names', () {
    test('finds one that is free, whatever the letter case', () {
      expect(freeName('a.txt', ['b.txt']), 'a.txt');
      expect(freeName('a.txt', ['A.TXT']), 'a (1).txt');
      expect(freeName('a.txt', ['a.txt', 'a (1).txt']), 'a (2).txt');
      expect(freeName('Camera', ['Camera']), 'Camera (1)');
      expect(freeName('.nomedia', ['.nomedia']), '.nomedia (1)');
    });
  });

  group('order', () {
    test('keeps folders first and turns around when chosen again', () async {
      final setup = await _open();
      final list = setup.list;
      expect(_names(list.visible), ['Camera', '.hidden', 'A.txt', 'b.txt']);

      list.sortBy(FileSortKey.size);
      expect(_names(list.visible), ['Camera', 'A.txt', '.hidden', 'b.txt']);
      list.sortBy(FileSortKey.size);
      expect(_names(list.visible), ['Camera', 'b.txt', '.hidden', 'A.txt']);
      list.sortBy(FileSortKey.modified);
      expect(_names(list.visible), ['Camera', 'b.txt', '.hidden', 'A.txt']);
    });
  });

  group('selection', () {
    test('ticks a range from the last one ticked', () async {
      final setup = await _open();
      setup.list
        ..toggle(_entry(setup, 'b.txt'))
        ..selectTo(_entry(setup, '.hidden'));

      expect(_names(setup.list.selection), ['.hidden', 'A.txt', 'b.txt']);
    });

    test('never includes what is not shown', () async {
      final setup = await _open();
      setup.list
        ..selectAll()
        ..toggleHidden()
        ..search('.TXT');

      expect(_names(setup.list.visible), ['A.txt', 'b.txt']);
      expect(_names(setup.list.selection), ['A.txt', 'b.txt']);
    });

    test('is dropped in another folder, before its files are read', () async {
      final setup = await _open();
      setup.list
        ..selectAll()
        ..search('a');

      final opening = setup.files.open('/sdcard/Camera');
      expect(setup.list.visible, isEmpty);
      expect(setup.list.selection, isEmpty);

      await opening;
      expect(setup.list.selection, isEmpty);
      expect(setup.list.visible, hasLength(4));
    });
  });

  test('goes back and forward', () async {
    final (:files, adb: _, list: _) = await _open();
    await files.open('/sdcard/Camera');
    await files.open('/sdcard/Camera/x');

    await files.back();
    expect(files.path, '/sdcard/Camera');
    await files.back();
    expect(files.path, '/sdcard');
    expect(files.canGoBack, isFalse);
    await files.forward();
    expect(files.path, '/sdcard/Camera');

    await files.open('/sdcard/Movies');
    expect(files.canGoForward, isFalse);
  });

  group('changes', () {
    test('deletes everything in one command', () async {
      final setup = await _open();

      await setup.files.delete([
        _entry(setup, 'Camera'),
        _entry(setup, 'b.txt'),
      ]);

      expect(_changes(setup.adb), ["rm -rf '/sdcard/Camera' '/sdcard/b.txt'"]);
    });

    test('renames, but not onto another file', () async {
      final setup = await _open();
      final entry = _entry(setup, 'b.txt');

      expect(await setup.files.rename(entry, "it's.txt"), isNull);
      expect(_changes(setup.adb), [
        "mv '/sdcard/b.txt' '/sdcard/it'\\''s.txt'",
      ]);

      setup.adb.commands.clear();
      expect(await setup.files.rename(entry, 'a.TXT'), isA<AdbException>());
      expect(_changes(setup.adb), isEmpty);
    });

    test('pastes a copy beside a file of the same name', () async {
      final setup = await _open();
      setup.files.copy([_entry(setup, 'b.txt')]);

      expect(await setup.files.paste(), isNull);

      expect(_changes(setup.adb), [
        "cp -R '/sdcard/b.txt' '/sdcard/b (1).txt'",
      ]);
      // A copy can be pasted again.
      expect(setup.files.clipboard, isNotNull);
    });

    test('moves what was cut, once', () async {
      final setup = await _open();
      setup.files.cut([_entry(setup, 'b.txt'), _entry(setup, 'A.txt')]);
      expect(setup.files.canPaste, isFalse);

      await setup.files.open('/sdcard/Movies');
      expect(await setup.files.paste(), isNull);

      expect(_changes(setup.adb), [
        "mv '/sdcard/b.txt' '/sdcard/Movies/b (1).txt'",
        "mv '/sdcard/A.txt' '/sdcard/Movies/A (1).txt'",
      ]);
      expect(setup.files.clipboard, isNull);
    });

    test('does not put a folder inside itself', () async {
      final setup = await _open();
      final clipboard = FileClipboard(
        folder: '/sdcard',
        entries: [_entry(setup, 'Camera')],
        isMove: false,
      );

      expect(clipboard.fits('/sdcard/Camera'), isFalse);
      expect(clipboard.fits('/sdcard/Camera/Trip'), isFalse);
      expect(clipboard.fits('/sdcard/Camera2'), isTrue);
      expect(clipboard.fits('/sdcard'), isTrue);
    });
  });

  group('between shared storage and an app', () {
    const private = '/data/data/com.a/files';

    test('moves in by copying, then deleting the original', () async {
      final adb = FakeAdbClient();
      await FileArranger(
        adb,
        FileRepository(adb),
      ).move('s1', '/sdcard/a.db', '$private/b.db');

      final commands = _changes(adb);
      expect(commands[1], startsWith("cp -R '/sdcard/a.db' /data/local/tmp/"));
      expect(commands[2], startsWith("mv '/data/local/tmp/"));
      expect(commands[3], contains("| run-as com.a tar -xf - -C '$private'"));
      expect(commands.last, "rm -rf '/sdcard/a.db'");
    });

    test('keeps the original when the copy fails', () async {
      final adb = FakeAdbClient(
        (command) => command.contains('run-as com.a tar')
            ? const AdbOutput(exitCode: 1, stderr: 'no space')
            : const AdbOutput(),
      );
      final moving = FileArranger(
        adb,
        FileRepository(adb),
      ).move('s1', '/sdcard/a.db', '$private/a.db');

      await expectLater(moving, throwsA(isA<AdbException>()));

      final commands = _changes(adb);
      expect(commands, isNot(contains("rm -rf '/sdcard/a.db'")));
      // Only the unfinished copy is removed.
      expect(commands.last, "run-as com.a rm -rf '$private/a.db'");
    });
  });
}
