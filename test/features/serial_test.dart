import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/devices/data/device_repository.dart';
import 'package:adb_dashboard/features/devices/domain/device.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

const _wireless = 'adb-ABC123XYZ-q1W2e3._adb-tls-connect._tcp';

Device _device(String serial, {String? hardwareSerial}) => Device(
  serial: serial,
  state: DeviceState.online,
  hardwareSerial: hardwareSerial,
);

void main() {
  group('serial number', () {
    test('is read out of a wireless debugging name', () {
      expect(_device(_wireless).serialNumber, 'ABC123XYZ');
      const second = 'adb-ABC123XYZ-q1W2e3 (2)._adb-tls-connect._tcp';
      expect(_device(second).serialNumber, 'ABC123XYZ');
      expect(_device('ABC123XYZ').serialNumber, 'ABC123XYZ');
    });

    test('keeps the adb name of an emulator', () {
      final emulator = _device('emulator-5554', hardwareSerial: 'EMULATOR1');

      expect(emulator.serialNumber, 'emulator-5554');
    });

    test('is asked of a device connected by address', () async {
      var list = '10.0.0.2:5555 device';
      var hardware = 'FIRST1';
      final repository = DeviceRepository(
        FakeAdbClient(
          (command) => AdbOutput(
            stdout: command == 'devices -l' ? list : '16\n36\n$hardware\n',
          ),
        ),
      );

      expect((await repository.devices()).single.serialNumber, 'FIRST1');

      // Another device may later be given the same address.
      list = '';
      await repository.devices();
      list = '10.0.0.2:5555 device';
      hardware = 'SECOND2';
      expect((await repository.devices()).single.serialNumber, 'SECOND2');
    });
  });

  testWidgets('shows the serial number once while hovered', (tester) async {
    await pumpApp(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);

    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('emulator-5554')));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('emulator-5554'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('emulator-5554')).dx,
      tester.getTopLeft(find.text('Serial number')).dx,
    );
    await closeApp(tester);
  });

  testWidgets('copies the serial number from a right-click menu', (
    tester,
  ) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text']);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpApp(
      tester,
      respond: (command) => command == 'devices -l'
          ? const AdbOutput(stdout: '$_wireless device model:Test_Phone\n')
          : respondWithFixtures(command),
    );
    expect(find.text(_wireless), findsNothing);

    await tester.tap(find.text('ABC123XYZ'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy serial number'));
    await tester.pumpAndSettle();

    expect(copied, ['ABC123XYZ']);
    expect(find.text('Serial number copied.'), findsOneWidget);
    await closeApp(tester);
  });
}
