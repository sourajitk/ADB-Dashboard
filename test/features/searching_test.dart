import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/devices/data/device_repository.dart';
import 'package:adb_dashboard/features/devices/presentation/devices_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

const _searching = 'Checking for devices on your network…';

DevicesController _controller(FakeAdbClient adb) => DevicesController(
  DeviceRepository(adb),
  pollInterval: const Duration(seconds: 3),
  discoveryTime: const Duration(seconds: 8),
);

void main() {
  testWidgets('keeps searching until the time is up, then says none', (
    tester,
  ) async {
    final controller = _controller(FakeAdbClient());
    addTearDown(controller.dispose);

    controller.start();
    await tester.pump();
    expect(controller.hasLoaded, isTrue);
    expect(controller.isSearching, isTrue);

    await tester.pump(const Duration(seconds: 7));
    expect(controller.isSearching, isTrue);

    await tester.pump(const Duration(seconds: 2));
    expect(controller.isSearching, isFalse);
  });

  testWidgets('stops searching as soon as a device turns up', (tester) async {
    var list = '';
    final controller = _controller(
      FakeAdbClient((command) => AdbOutput(stdout: list)),
    );
    addTearDown(controller.dispose);
    controller.start();
    await tester.pump();
    expect(controller.isSearching, isTrue);

    list = 'emulator-5554 device';
    await tester.pump(const Duration(seconds: 3));

    expect(controller.devices, isNotEmpty);
    expect(controller.isSearching, isFalse);
  });

  testWidgets('says it is checking before it says there are no devices', (
    tester,
  ) async {
    await pumpApp(
      tester,
      respond: (command) => command == 'devices -l'
          ? const AdbOutput()
          : respondWithFixtures(command),
    );

    expect(find.text(_searching), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No devices yet'), findsNothing);

    await tester.pump(const Duration(seconds: 9));

    expect(find.text(_searching), findsNothing);
    expect(find.text('No devices yet'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('shows devices at once, without the checking message', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Test Phone'), findsOneWidget);
    expect(find.text(_searching), findsNothing);
    await closeApp(tester);
  });

  testWidgets('reports a missing adb at once', (tester) async {
    await pumpApp(
      tester,
      respond: (_) => throw const AdbException(AdbFailure.notFound),
    );

    expect(find.text('ADB not found'), findsOneWidget);
    expect(find.text(_searching), findsNothing);
    await closeApp(tester);
  });
}
