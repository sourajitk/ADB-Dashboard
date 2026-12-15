import 'dart:io';

import 'package:adb_dashboard/app/palettes.dart';
import 'package:adb_dashboard/app/theme.dart';
import 'package:adb_dashboard/features/about/about_info.dart';
import 'package:adb_dashboard/features/about/link_opener.dart';
import 'package:adb_dashboard/features/settings/presentation/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

void main() {
  test('settings survive a reload and can return to detection', () async {
    final store = MemorySettingsStore();
    AppSettings build() => AppSettings(store, detectAdb: () => '/found/adb');
    final settings = build();
    await settings.chooseAdb('/mine/adb');
    await settings.setThemeMode(ThemeMode.light);

    final reloaded = build();
    await reloaded.load();
    expect(reloaded.adbPath, '/mine/adb');
    expect(reloaded.themeMode, ThemeMode.light);

    await reloaded.useDetectedAdb();
    expect(reloaded.adbPath, '/found/adb');
    expect(store.values.containsKey('adbPath'), isFalse);
  });

  test('the color scheme and OLED black survive a reload', () async {
    final store = MemorySettingsStore();
    final settings = AppSettings(store, detectAdb: () => null);
    await settings.setPalette(AppPalette.rose);
    await settings.setOled(value: true);

    final reloaded = AppSettings(store, detectAdb: () => null);
    await reloaded.load();

    expect(reloaded.palette, AppPalette.rose);
    expect(reloaded.isOled, isTrue);
  });

  test('OLED black changes only the dark theme', () {
    final dark = buildTheme(Brightness.dark, isOled: true);
    final light = buildTheme(Brightness.light, isOled: true);

    expect(dark.scaffoldBackgroundColor, Colors.black);
    expect(
      light.colorScheme.surface,
      buildTheme(Brightness.light).colorScheme.surface,
    );
  });

  test('chart lines stay readable in every color scheme', () {
    for (final palette in AppPalette.values) {
      for (final (brightness, isOled) in [
        (Brightness.light, false),
        (Brightness.dark, false),
        (Brightness.dark, true),
      ]) {
        final colors = buildTheme(
          brightness,
          palette: palette,
          isOled: isOled,
        ).colorScheme;
        final line = colors.primary.computeLuminance() + 0.05;
        final card = colors.surfaceContainerHighest.computeLuminance() + 0.05;
        final contrast = line > card ? line / card : card / line;

        expect(contrast, greaterThanOrEqualTo(3), reason: palette.name);
      }
    }
  });

  test('an unknown stored theme falls back to the system one', () async {
    final store = MemorySettingsStore()..values['themeMode'] = 'sepia';
    final settings = AppSettings(store, detectAdb: () => null);

    await settings.load();

    expect(settings.themeMode, ThemeMode.system);
  });

  test('the About page version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(pubspec)?[1];

    expect(AboutInfo.version, version);
  });

  test('only https links are handed to the system', () async {
    const opener = SystemLinkOpener();

    expect(await opener.open(Uri.parse('file:///etc/hosts')), isFalse);
  });
}
