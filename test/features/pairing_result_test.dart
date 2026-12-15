import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/devices/data/device_repository.dart';
import 'package:adb_dashboard/features/overview/presentation/overview_screen.dart';
import 'package:adb_dashboard/features/pairing/presentation/pairing_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

AdbOutput _out(String stdout) => AdbOutput(stdout: stdout);

/// A phone on USB that, once switched, is also listed on Wi-Fi.
AdbOutput Function(String) _usbPhone({required bool Function() isOnWifi}) =>
    (command) {
      if (command == 'devices -l') {
        return _out(
          'R52W90 device usb:1 model:Pixel_8\n'
          '${isOnWifi() ? '192.168.1.24:5555 device model:Pixel_8\n' : ''}',
        );
      }
      if (command.contains('ip -f inet')) {
        return _out('inet 192.168.1.24/24 brd 192.168.1.255');
      }
      if (command == 'connect 192.168.1.24:5555') {
        return _out('connected to 192.168.1.24:5555');
      }
      return respondWithFixtures(command);
    };

Future<void> _switchToWifi(
  WidgetTester tester, {
  required void Function() onConnect,
}) async {
  await tester.tap(find.text('Pair device').first);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.text('USB to Wi-Fi'));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(find.text('Switch Pixel 8 to Wi-Fi'));
  onConnect();
  // adb restarts after `tcpip`, which the app waits two seconds for.
  await tester.pump(const Duration(seconds: 3));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  test('remembers where the device connected, until reset', () async {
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
    expect(pairing.connectedAddress, '10.0.0.2:41000');
    expect(pairing.pairedHost, '10.0.0.2');

    pairing.reset();
    expect(pairing.status, PairingStatus.idle);
    expect(pairing.connectedAddress, isNull);
    expect(pairing.pairedHost, isNull);
    pairing.dispose();
  });

  test('a device that paired but did not connect has no address', () async {
    final adb = FakeAdbClient((command) {
      if (command.startsWith('pair ')) {
        return _out('Successfully paired to 10.0.0.2:37000');
      }
      return _out('');
    });
    final pairing = PairingController(
      DeviceRepository(adb),
      pollInterval: Duration.zero,
    );

    await pairing.pairWithCode('10.0.0.2:37000', '123456');

    expect(pairing.status, PairingStatus.pairedOnly);
    expect(pairing.pairedHost, '10.0.0.2');
    expect(pairing.connectedAddress, isNull);
    pairing.dispose();
  });

  testWidgets('shows which device connected, and where', (tester) async {
    var isOnWifi = false;
    await pumpApp(tester, respond: _usbPhone(isOnWifi: () => isOnWifi));
    await _switchToWifi(tester, onConnect: () => isOnWifi = true);

    // The device table behind the dialog lists the same phone.
    Finder inDialog(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(text),
    );
    expect(inDialog('Device connected'), findsOneWidget);
    expect(inDialog('Pixel 8'), findsOneWidget);
    expect(inDialog('Android 16 · API 36'), findsOneWidget);
    // Selectable text is found twice: as the widget and as its editable text.
    expect(inDialog('192.168.1.24:5555'), findsWidgets);
    expect(inDialog('Wi-Fi'), findsOneWidget);
    expect(inDialog('Switch Pixel 8 to Wi-Fi'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('goes back to the methods to pair another device', (
    tester,
  ) async {
    var isOnWifi = false;
    await pumpApp(tester, respond: _usbPhone(isOnWifi: () => isOnWifi));
    await _switchToWifi(tester, onConnect: () => isOnWifi = true);

    await tester.tap(find.text('Pair another device'));
    await tester.pump();

    expect(find.text('Device connected'), findsNothing);
    expect(find.text('USB to Wi-Fi'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('opens the overview of the device that connected', (
    tester,
  ) async {
    var isOnWifi = false;
    await pumpApp(tester, respond: _usbPhone(isOnWifi: () => isOnWifi));
    await _switchToWifi(tester, onConnect: () => isOnWifi = true);

    await tester.tap(find.widgetWithText(FilledButton, 'Open overview'));
    await tester.pumpAndSettle();

    expect(find.text('Pair a new device'), findsNothing);
    expect(find.byType(OverviewScreen), findsOneWidget);
    await closeApp(tester);
  });
}
