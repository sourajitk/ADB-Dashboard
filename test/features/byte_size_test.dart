import 'package:adb_dashboard/l10n/app_localizations_en.dart';
import 'package:adb_dashboard/shared/byte_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('writes sizes in the unit they fill', () {
    final l10n = AppLocalizationsEn();

    expect(
      [
        512,
        14336,
        1258291,
        39845888,
        3 << 30,
      ].map((bytes) => formatBytes(l10n, bytes)),
      ['512 B', '14 KB', '1.2 MB', '38 MB', '3.0 GB'],
    );
  });
}
