import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/apps/data/apk_installer.dart';
import 'package:adb_dashboard/features/apps/domain/apk_install.dart';
import 'package:adb_dashboard/features/batch/domain/batch.dart';
import 'package:adb_dashboard/features/batch/presentation/batch_controller.dart';
import 'package:adb_dashboard/features/controls/data/controls_repository.dart';
import 'package:adb_dashboard/features/controls/domain/controls.dart';
import 'package:adb_dashboard/features/devices/domain/device.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:adb_dashboard/features/overview/data/device_info_repository.dart';
import 'package:adb_dashboard/features/overview/data/info_parsers.dart';
import 'package:adb_dashboard/features/overview/presentation/screen_recorder.dart';
import 'package:adb_dashboard/features/performance/data/performance_repository.dart';
import 'package:adb_dashboard/features/performance/presentation/performance_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

AdbOutput _out(String stdout) => AdbOutput(stdout: stdout);

const _battery = '''
Current Battery Service state:
  USB powered: true
  Time when the latest updated value of level: 5
  status: 5
  level: 87
  temperature: 246
''';

const _disk = '''
Filesystem     1K-blocks    Used Available Use% Mounted on
/dev/block/sda28 105082348 3645856 101305420   4% /data/user/0
''';

Device _device(String serial, {DeviceState state = DeviceState.online}) =>
    Device(serial: serial, state: state, model: serial);

void main() {
  group('device information', () {
    test('parses battery, storage and display output', () {
      final battery = parseBattery(_battery);
      expect(battery.level, 87);
      expect(battery.isCharging, isTrue);
      expect(battery.celsius, 24.6);

      final storage = parseStorage(_disk);
      expect(storage.totalKb, 105082348);
      expect(storage.freeKb, 101305420);

      const density = 'Physical density: 420\nOverride density: 384\n';
      expect(parseWindowManager(density), '384');
      expect(parseWindowManager('Physical size: 1080x2220'), '1080x2220');
      expect(parseWindowManager(''), isNull);
    });

    test('reads available rather than unused RAM', () {
      final memory = parseMemory(
        'MemTotal:       11500000 kB\n'
        'MemFree:          200000 kB\n'
        'MemAvailable:    5200000 kB\n',
      );

      expect(memory.totalKb, 11500000);
      expect(memory.freeKb, 5200000);
    });

    test('a screenshot is pulled and then removed from the device', () async {
      final adb = FakeAdbClient();
      final repository = DeviceInfoRepository(
        adb,
        clock: () => DateTime(2026, 12, 14, 9, 5, 3),
      );

      await repository.screenshot('a1', '/tmp/shots', tag: '10.0.0.2:5555');

      const name = 'screenshot-10_0_0_2_5555-2026-12-14-09-05-03.png';
      expect(adb.commands, [
        '-s a1 shell screencap -p /sdcard/$name',
        '-s a1 pull /sdcard/$name /tmp/shots/$name',
        "-s a1 shell rm -f '/sdcard/$name'",
      ]);
    });

    test('a recording stays stoppable while it runs', () async {
      final recorder = ScreenRecorder(DeviceInfoRepository(FakeAdbClient()));

      final done = recorder.record('a1', '/tmp');
      expect(recorder.isRecording('a1'), isTrue);
      expect(await done, isNull);
      expect(recorder.isRecording('a1'), isFalse);
      recorder.dispose();
    });
  });

  group('controls', () {
    test('reads switches, treating unset values as off', () async {
      final adb = FakeAdbClient(
        (command) => _out(switch (command.split('shell ').last) {
          'cmd uimode night' => 'Night mode: yes\n',
          'settings get global stay_on_while_plugged_in' => '15\n',
          _ => 'null\n',
        }),
      );

      final settings = await ControlsRepository(adb).settings('a1');

      expect(settings[DeviceSetting.darkTheme], isTrue);
      expect(settings[DeviceSetting.stayAwake], isTrue);
      expect(settings[DeviceSetting.showTaps], isFalse);
      expect(settings[DeviceSetting.noAnimations], isFalse);
    });

    test('refuses display values and sockets that are not valid', () async {
      final adb = FakeAdbClient();
      final repository = ControlsRepository(adb);

      await expectLater(
        repository.setDisplay('a1', size: '1x1; reboot', density: 400),
        throwsA(isA<AdbException>()),
      );
      expect(
        () => repository.addPortRule(
          'a1',
          const PortRule(isReverse: true, from: 'tcp:1 x', to: 'tcp:2'),
        ),
        throwsA(isA<AdbException>()),
      );
      expect(adb.commands, isEmpty);
    });

    test('lists only the port rules of the chosen device', () async {
      final adb = FakeAdbClient(
        (command) => _out(switch (command) {
          '-s a1 forward --list' => 'a1 tcp:9000 tcp:9001\nb2 tcp:1 tcp:2\n',
          _ => 'UsbFfs tcp:8081 tcp:8081\n',
        }),
      );

      final rules = await ControlsRepository(adb).portRules('a1');

      expect(
        [for (final rule in rules) (rule.isReverse, rule.from, rule.to)],
        [(false, 'tcp:9000', 'tcp:9001'), (true, 'tcp:8081', 'tcp:8081')],
      );
    });
  });

  group('performance', () {
    test('lists at most eight processes, without top itself', () async {
      final adb = FakeAdbClient(
        (_) => _out(
          [
            '1 9.0 1M top',
            for (var pid = 2; pid < 14; pid++) '$pid 1.0 1M process$pid',
          ].join('\n'),
        ),
      );

      final processes = await PerformanceRepository(adb).processes('a1');

      expect(processes, hasLength(8));
      expect(processes.first.name, 'process2');
    });

    test('parses processes and the app on screen', () {
      final processes = parseProcesses(
        '17108 16.6 5.7M top\n 7759  3.3 327M system_server\n',
      );
      expect(processes.first.name, 'top');
      expect(processes.last.pid, 7759);
      expect(processes.last.memory, '327M');

      expect(
        parseForegroundPackage(
          '  topResumedActivity=ActivityRecord{1a u0 com.a.b/.Main t1}',
        ),
        'com.a.b',
      );
    });

    test('derives load and frame rate from two samples', () async {
      var pass = 0;
      final adb = FakeAdbClient((command) {
        if (command.contains('dumpsys activity')) {
          pass++;
          return _out('topResumedActivity=ActivityRecord{1 u0 a.b/.C t1}');
        }
        if (command.contains('/proc/stat')) {
          return _out(
            'cpu  ${100 * pass} 0 0 ${300 * pass} 0 0 0 0 0 0\n'
            '  TOTAL PSS:   204800   TOTAL RSS: 1\n'
            'Total frames rendered: ${60 * pass}\n',
          );
        }
        return _out('');
      });
      var seconds = 0;
      final controller = PerformanceController(
        PerformanceRepository(adb),
        'a1',
        clock: () => DateTime(2026).add(Duration(seconds: seconds += 2)),
      );

      await controller.sample();
      await controller.sample();

      expect(controller.samples.first.cpuPercent, isNull);
      expect(controller.samples.last.cpuPercent, 25);
      expect(controller.samples.last.memoryMb, 200);
      expect(controller.samples.last.framesPerSecond, 30);
      controller.dispose();
    });
  });

  group('batch', () {
    BatchController build(FakeAdbClient adb, MemoryCommandStore store) =>
        BatchController(
          installer: ApkInstaller(
            adb,
            FileRepository(adb, localSize: (_) async => 100),
          ),
          device: DeviceInfoRepository(adb),
          store: store,
        );

    test('reports each device separately', () async {
      final adb = FakeAdbClient(
        (command) => command.startsWith('-s bad ')
            ? const AdbOutput(exitCode: 1, stderr: 'device gone')
            : const AdbOutput(),
      );
      final batch = build(adb, MemoryCommandStore());

      final fractions = <double?>[];
      batch.addListener(() => fractions.add(batch.fraction));
      await batch.run(BatchAction.reboot, [_device('ok'), _device('bad')]);

      expect(
        [for (final r in batch.results) r.status],
        [BatchStatus.succeeded, BatchStatus.failed],
      );
      expect(batch.results.last.message, contains('device gone'));
      // What cannot be measured counts by the devices that are done.
      expect(fractions, [null, 0.5, 1, 1]);
      expect(batch.finishedCount, 2);
      batch.dispose();
    });

    test('installs every APK even if one of them fails', () async {
      final adb = FakeAdbClient(
        (command) => switch (command) {
          _ when command.contains("b.apk'; pm install") => const AdbOutput(
            stdout: 'Failure [INSTALL_FAILED_OLDER_SDK]',
          ),
          _ when command.contains('pm install') => const AdbOutput(
            stdout: 'Success',
          ),
          _ => const AdbOutput(),
        },
      );
      final batch = build(adb, MemoryCommandStore());
      final fractions = <double?>[];
      batch.addListener(() => fractions.add(batch.fraction));

      await batch.run(
        BatchAction.installApk,
        [_device('one')],
        apks: ['/x/a.apk', '/x/b.apk', r'C:\y\c.apk'],
      );

      final result = batch.results.single;
      expect(result.status, BatchStatus.failed);
      expect(
        [for (final install in result.installs) install.fileName],
        ['a.apk', 'b.apk', 'c.apk'],
      );
      expect(
        [for (final install in result.installs) install.phase],
        [ApkPhase.done, ApkPhase.failed, ApkPhase.done],
      );
      expect(result.installs[1].error?.detail, contains('OLDER_SDK'));
      final measured = fractions.nonNulls.toList();
      expect(measured, [...measured]..sort(), reason: 'never goes back');
      expect(measured.last, 1);
      // Nothing stays behind on the device.
      final made = adb.commands.where((c) => c.contains('mkdir')).length;
      final removed = adb.commands.where((c) => c.contains('rm -rf')).length;
      expect((made, removed), (3, 3));
      batch.dispose();
    });

    test('leaves out unticked and offline devices', () {
      final batch = build(FakeAdbClient(), MemoryCommandStore());
      final online = _device('a');

      expect(batch.isSelected(online), isTrue);
      batch.toggle(online);
      expect(batch.isSelected(online), isFalse);
      expect(
        batch.isSelected(_device('b', state: DeviceState.offline)),
        isFalse,
      );
      batch.dispose();
    });

    test('keeps saved commands in the store', () async {
      final store = MemoryCommandStore();
      final batch = build(FakeAdbClient(), store);
      const command = SavedCommand(name: 'Uptime', command: 'uptime');

      await batch.addCommand(command);
      expect(store.commands, [command]);
      await batch.removeCommand(command);
      expect(store.commands, isEmpty);
      batch.dispose();
    });
  });
}
