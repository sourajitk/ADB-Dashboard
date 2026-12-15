import 'package:adb_dashboard/features/apps/data/app_parsers.dart';
import 'package:adb_dashboard/features/devices/data/device_parsers.dart';
import 'package:adb_dashboard/features/devices/domain/device.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:adb_dashboard/features/files/domain/remote_entry.dart';
import 'package:adb_dashboard/features/logcat/domain/log_entry.dart';
import 'package:adb_dashboard/features/pairing/domain/address.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  test('parses device states, models and link types', () {
    final devices = parseDeviceList('''
List of devices attached
R52W90ABCDE    device usb:1-1 product:x model:SM_X710 transport_id:1
a1b2c3d4       unauthorized usb:1-2 transport_id:2
192.168.1.24:41533 device product:shiba model:Pixel_8 transport_id:3
adb-XY (2)._adb-tls-connect._tcp offline transport_id:4
emulator-5554  device transport_id:5
0123           no permissions (udev rules); see [http://x]
''');

    expect(devices.map((d) => d.state), [
      DeviceState.online,
      DeviceState.unauthorized,
      DeviceState.online,
      DeviceState.offline,
      DeviceState.online,
      DeviceState.noPermissions,
    ]);
    expect(devices.map((d) => d.link).take(5), [
      DeviceLink.usb,
      DeviceLink.usb,
      DeviceLink.wifi,
      DeviceLink.wifi,
      DeviceLink.emulator,
    ]);
    expect(devices.first.name, 'SM X710');
    expect(devices[3].serial, 'adb-XY (2)._adb-tls-connect._tcp');
  });

  test(
    'tells recovery, sideload and other states that are not ready apart',
    () {
      final devices = parseDeviceList('''
List of devices attached
aaaa           recovery transport_id:1
bbbb           sideload transport_id:2
cccc           bootloader transport_id:3
''');

      expect(devices.map((d) => d.state), [
        DeviceState.recovery,
        DeviceState.sideload,
        DeviceState.other,
      ]);
    },
  );

  test('parses mDNS services and ignores the header', () {
    final services = parseMdnsServices('''
List of discovered mdns services
adb-R5-abc\t_adb-tls-connect._tcp.\t192.168.1.31:40000
studio-x\t_adb-tls-pairing._tcp\t192.168.1.47:37123
''');

    expect(services, hasLength(2));
    expect(services.first.isConnect, isTrue);
    expect(services.last.isPairing, isTrue);
    expect(services.last.host, '192.168.1.47');
  });

  test('parses packages sorted by name', () {
    final apps = parsePackageList(
      'package:com.b versionCode:2\npackage:com.a versionCode:10\nnoise\n',
    );

    expect(apps.map((a) => a.packageName), ['com.a', 'com.b']);
    expect(apps.first.versionCode, '10');
  });

  test('reads the permissions of the first user', () {
    final permissions = parsePermissions('''
    requested permissions:
      android.permission.CAMERA
    User 0:
      runtime permissions:
        android.permission.CAMERA: granted=true, flags=[ USER_SET]
        android.permission.ACCESS_FINE_LOCATION: granted=false
    User 10:
      runtime permissions:
        android.permission.CAMERA: granted=false
''');

    expect(permissions.map((p) => (p.title, p.isGranted)), [
      ('Camera', true),
      ('Access fine location', false),
    ]);
  });

  test('reads app metadata and skips broken lines', () {
    final found = parseAppMetadata(
      '${helperInfo('com.a', label: 'Café\tA', version: '2', bytes: 5)}\r\n'
      '${helperInfo('com.b', label: '', version: '', isDebuggable: true)}\n'
      'com.c\tnot base64!\t\t1\t0\n'
      'WARNING: linker\n',
    );

    expect(found.keys, ['com.a', 'com.b']);
    expect(found['com.a']!.label, 'Café\tA');
    expect(found['com.a']!.sizeBytes, 5);
    expect(found['com.b']!.label, isNull);
    expect(found['com.b']!.versionName, isNull);
    expect(found['com.b']!.sizeBytes, isNull);
    expect(found['com.b']!.isDebuggable, isTrue);
  });

  test('names the packages that have a process', () {
    expect(parseProcessPackages('NAME\ninit\ncom.a\ncom.b:remote\r\n\n'), {
      'init',
      'com.a',
      'com.b',
    });
  });

  test('parses a listing with spaces, links and folders first', () {
    final entries = parseListing('''
total 12
-rw-rw---- 1 u0_a1 media_rw 14336 2026-12-14 12:04 crash report.txt
drwxrws--- 2 u0_a1 media_rw 3452 2026-12-14 11:02 Screenshots
lrw-r--r-- 1 root root 21 2009-01-01 00:00 sd -> /storage/self/primary
ls: ./secret: Permission denied
''');

    expect(entries.map((e) => e.name), [
      'Screenshots',
      'crash report.txt',
      'sd',
    ]);
    expect(entries[1].size, 14336);
    expect(entries.last.isBrowsable, isTrue);
  });

  test('joins and walks up remote paths', () {
    expect(joinRemote('/', 'sdcard'), '/sdcard');
    expect(joinRemote('/sdcard', 'a b'), '/sdcard/a b');
    expect(parentOfRemote('/sdcard/Download'), '/sdcard');
    expect(parentOfRemote('/sdcard'), '/');
    expect(isValidRemoteName('..'), isFalse);
    expect(isValidRemoteName('a/b'), isFalse);
  });

  test('parses threadtime log lines and keeps other lines', () {
    final entry = parseLogLine(
      '12-14 12:04:13.447  8421  8440 E AndroidRuntime: FATAL: main',
    );

    expect(entry.level, LogLevel.error);
    expect(entry.pid, 8421);
    expect(entry.tag, 'AndroidRuntime');
    expect(entry.message, 'FATAL: main');
    expect(parseLogLine('--------- beginning of main').tag, isEmpty);
  });

  test('normalizes connect addresses', () {
    expect(normalizeAddress(' 10.0.0.2 '), '10.0.0.2:5555');
    expect(normalizeAddress('phone.local:4000'), 'phone.local:4000');
    expect(normalizeAddress('10.0.0.2:99999'), isNull);
    expect(normalizeAddress('a b'), isNull);
    expect(isValidPairingCode('12345'), isFalse);
  });
}
