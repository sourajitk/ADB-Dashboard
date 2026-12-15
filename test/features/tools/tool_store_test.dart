import 'dart:io';
import 'dart:typed_data';

import 'package:adb_dashboard/features/tools/data/tool_store.dart';
import 'package:adb_dashboard/features/tools/domain/tool.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_tools.dart';

Uint8List _zip(Map<String, String> files) {
  final archive = Archive();
  files.forEach((name, text) {
    archive.addFile(
      ArchiveFile.bytes(name, Uint8List.fromList(text.codeUnits)),
    );
  });
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  late Directory temp;
  late DiskToolStore store;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('tool_store_test');
    store = DiskToolStore(Directory('${temp.path}/tools'));
  });

  tearDown(() => temp.delete(recursive: true));

  Future<File> archiveOf(Uint8List bytes) =>
      File('${temp.path}/download.zip').writeAsBytes(bytes);

  test('has nothing installed to begin with', () async {
    expect(await store.installed(Tool.adb), isNull);
  });

  test('unpacks a tool and remembers it as the one in use', () async {
    final installed = await store.install(
      releaseOf(Tool.adb, '37.0.4'),
      await archiveOf(_zip({'platform-tools/adb': 'program'})),
    );
    expect(installed.version, '37.0.4');
    expect(await File(installed.executable).readAsString(), 'program');
    if (!Platform.isWindows) {
      expect(File(installed.executable).statSync().mode & 0x40, isNot(0));
    }

    final again = await store.installed(Tool.adb);
    expect(again?.version, '37.0.4');
    expect(again?.executable, installed.executable);
  });

  test('keeps only the newest version after an update', () async {
    await store.install(
      releaseOf(Tool.adb, '36.0.0'),
      await archiveOf(_zip({'platform-tools/adb': 'old'})),
    );
    final updated = await store.install(
      releaseOf(Tool.adb, '37.0.4'),
      await archiveOf(_zip({'platform-tools/adb': 'new'})),
    );
    expect(await File(updated.executable).readAsString(), 'new');
    expect(
      Directory('${store.folder}/adb/36.0.0').existsSync(),
      isFalse,
      reason: 'the old version is removed',
    );
  });

  test('refuses an archive without the program', () async {
    await expectLater(
      store.install(
        releaseOf(Tool.adb, '37.0.4'),
        await archiveOf(_zip({'platform-tools/readme.txt': 'text'})),
      ),
      throwsA(
        isA<ToolException>().having(
          (e) => e.failure,
          'failure',
          ToolFailure.damagedArchive,
        ),
      ),
    );
    expect(await store.installed(Tool.adb), isNull);
    expect(
      Directory('${store.folder}/adb').listSync().whereType<Directory>(),
      isEmpty,
    );
  });

  test('refuses something that is not an archive', () async {
    await expectLater(
      store.install(
        releaseOf(Tool.adb, '37.0.4'),
        await archiveOf(Uint8List.fromList('not an archive'.codeUnits)),
      ),
      throwsA(isA<ToolException>()),
    );
    expect(await store.installed(Tool.adb), isNull);
  });

  test('does not write outside its folder for a path that climbs', () async {
    final escaped = File('${temp.path}/tools/adb/escaped.txt');
    try {
      await store.install(
        releaseOf(Tool.adb, '37.0.4'),
        await archiveOf(
          _zip({'../../escaped.txt': 'bad', 'platform-tools/adb': 'ok'}),
        ),
      );
    } on ToolException {
      // Refusing the whole archive is as good as skipping the entry.
    }
    expect(escaped.existsSync(), isFalse);
    expect(File('${temp.path}/tools/escaped.txt').existsSync(), isFalse);
    expect(File('${temp.path}/escaped.txt').existsSync(), isFalse);
  });

  test('refuses a version that is not a plain name', () async {
    await expectLater(
      store.install(
        releaseOf(Tool.adb, '../../x'),
        await archiveOf(_zip({'adb': 'program'})),
      ),
      throwsA(isA<ToolException>()),
    );
  });

  test('ignores a pointer that names something else', () async {
    await Directory('${store.folder}/adb').create(recursive: true);
    await File('${store.folder}/adb/current').writeAsString('../../etc');
    expect(await store.installed(Tool.adb), isNull);
  });
}
