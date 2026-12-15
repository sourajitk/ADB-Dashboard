import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/apps/data/app_repository.dart';
import 'package:adb_dashboard/features/devices/data/device_repository.dart';
import 'package:adb_dashboard/features/devices/presentation/devices_controller.dart';
import 'package:adb_dashboard/features/logcat/presentation/logcat_controller.dart';
import 'package:adb_dashboard/features/pairing/presentation/pairing_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_adb_client.dart';

AdbOutput _out(String stdout) => AdbOutput(stdout: stdout);

void main() {
  test('connect fails when adb exits 0 with a failure message', () async {
    final repository = DeviceRepository(
      FakeAdbClient((_) => _out('failed to connect to 10.0.0.2:5555')),
    );

    await expectLater(
      repository.connect('10.0.0.2:5555'),
      throwsA(isA<AdbException>()),
    );
  });

  test('device list notifies only when something changed', () async {
    var list = 'emulator-5554 device';
    final adb = FakeAdbClient(
      (command) => _out(command == 'devices -l' ? list : ''),
    );
    final controller = DevicesController(DeviceRepository(adb));
    var notifications = 0;
    controller.addListener(() => notifications++);

    await controller.refresh();
    await controller.refresh();
    expect(notifications, 1);
    expect(controller.selected?.serial, 'emulator-5554');

    list = 'emulator-5554 offline';
    await controller.refresh();
    expect(notifications, 2);
    expect(controller.selected, isNull);
    controller.dispose();
  });

  test('QR pairing pairs then connects to the advertised port', () async {
    late final PairingController pairing;
    final adb = FakeAdbClient((command) {
      if (command == 'mdns services') {
        return _out(
          '${pairing.serviceName} _adb-tls-pairing._tcp 10.0.0.2:37000\n'
          'adb-x _adb-tls-connect._tcp 10.0.0.2:41000\n',
        );
      }
      if (command.startsWith('pair ')) {
        return _out('Successfully paired to 10.0.0.2:37000');
      }
      return _out('connected to 10.0.0.2:41000');
    });
    pairing = PairingController(
      DeviceRepository(adb),
      pollInterval: Duration.zero,
    );

    await pairing.pollQr();

    expect(pairing.status, PairingStatus.connected);
    expect(adb.commands, contains('connect 10.0.0.2:41000'));
    pairing.dispose();
  });

  test('a rejected pairing code is reported', () async {
    final pairing = PairingController(
      DeviceRepository(FakeAdbClient((_) => _out('Failed: Wrong password'))),
    );

    await pairing.pairWithCode('10.0.0.2:37000', '000000');

    expect(pairing.status, PairingStatus.failed);
    expect(pairing.error?.detail, 'Failed: Wrong password');
    pairing.dispose();
  });

  test('app actions refuse names that could inject shell text', () async {
    final adb = FakeAdbClient();

    await expectLater(
      AppRepository(adb).forceStop('serial', 'a; reboot'),
      throwsA(isA<AdbException>()),
    );
    expect(adb.commands, isEmpty);
  });

  test('logcat batches, filters and bounds its buffer', () async {
    final adb = FakeAdbClient();
    final log = LogcatController(
      adb,
      'serial',
      capacity: 3,
      batchInterval: Duration.zero,
    )..start();

    for (var i = 0; i < 5; i++) {
      adb.streams.single.add('line $i');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(log.entries.map((e) => e.message), ['line 2', 'line 3', 'line 4']);
    log.search('4');
    expect(log.entries, hasLength(1));

    await adb.streams.single.close();
    expect(log.hasEnded, isTrue);
    log.dispose();
  });
}
