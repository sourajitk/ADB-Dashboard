import 'dart:io';

import 'package:adb_dashboard/features/devices/domain/device.dart';
import 'package:adb_dashboard/shared/search_field.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';

/// Desktop platforms use a denser default, so sizes are checked as on macOS.
final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.bySubtype<ButtonStyleButton>(),
);

/// The built-in test font is far wider than real ones and would wrap labels,
/// so Roboto from the Flutter SDK stands in for the macOS system font.
Future<void> _loadRealFont() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final folder = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('.AppleSystemUIFont');
  for (final file in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf']) {
    final bytes = File('$folder/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadRealFont);

  testWidgets('header controls share one height and line up', (tester) async {
    await pumpApp(tester);

    final search = tester.getRect(find.byType(TextField));
    final connect = tester.getRect(_button('Connect by IP'));
    final pair = tester.getRect(_button('Pair device'));
    final fix = tester.getRect(_button('How to fix'));

    final refresh = tester.getRect(
      find.ancestor(
        of: find.byIcon(Icons.refresh),
        matching: find.byType(IconButton),
      ),
    );
    expect(refresh.size, const Size.square(40));
    expect(refresh.center.dy, connect.center.dy);

    for (final rect in [search, connect, pair, fix]) {
      expect(rect.height, 40);
    }
    expect(search.center.dy, connect.center.dy);
    expect(connect.size, pair.size);
    await closeApp(tester);
  }, variant: _macOS);

  testWidgets('the table lines up with the filters above it', (tester) async {
    await pumpApp(tester);

    final card = find.descendant(
      of: find.byType(Card),
      matching: find.byType(Material),
    );
    final filters = tester.getRect(find.text('All'));

    expect(tester.getRect(card.first).left, lessThan(filters.left));
    expect(
      tester.getRect(card.first).left,
      tester.getRect(find.byType(ListView).first).left,
    );
    final filter = tester.getRect(find.byType(SegmentedButton<DeviceLink?>));
    expect(filter.left, tester.getRect(card.first).left);
    expect(filter.width, lessThan(500));
    await closeApp(tester);
  }, variant: _macOS);

  testWidgets('a chosen segment gains a tick but not width', (tester) async {
    await pumpApp(tester);
    final filter = find.byType(SegmentedButton<DeviceLink?>);
    Finder tickBeside(String label) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Row)).first,
      matching: find.byIcon(Icons.check),
    );
    final before = tester.getSize(filter);
    expect(tickBeside('All'), findsOneWidget);

    await tester.tap(find.text('Emulators'));
    await tester.pumpAndSettle();

    expect(tickBeside('Emulators'), findsOneWidget);
    expect(tickBeside('All'), findsNothing);
    expect(tester.getSize(filter), before);
    await closeApp(tester);
  }, variant: _macOS);

  testWidgets('the search icon and hint are evenly padded', (tester) async {
    await pumpApp(tester);

    final field = tester.getRect(find.byType(TextField));
    final icon = tester.getRect(find.byIcon(Icons.search));
    final hint = tester.getRect(find.text('Search devices'));

    expect(icon.left - field.left, 16);
    expect(hint.left - icon.right, 8);
    expect(icon.center.dy, field.center.dy);
    await closeApp(tester);
  }, variant: _macOS);

  testWidgets('pickers and search fields match on each page', (tester) async {
    await pumpApp(tester);

    for (final page in ['Apps & files', 'Monitor']) {
      await openPage(tester, page);
      for (final field in tester.widgetList(find.byType(TextField))) {
        final size = tester.getSize(find.byWidget(field));
        expect(size.height, 40, reason: page);
      }
    }
    await closeApp(tester);
  }, variant: _macOS);

  testWidgets('app filter chips match the control height', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Apps & files');
    final chips = find.byType(FilterChip);
    final search = tester.getRect(find.byType(SearchField));
    Finder chip(String label) => find.widgetWithText(FilterChip, label);
    final width = tester.getSize(chip('Debuggable')).width;

    expect(chips, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(tester.getSize(chips.at(i)).height, 40);
      expect(tester.getCenter(chips.at(i)).dy, search.center.dy);
    }
    await tester.tap(chip('Debuggable'));
    await tester.pumpAndSettle();
    expect(tester.getSize(chip('Debuggable')).width, width);
    await closeApp(tester);
  }, variant: _macOS);

  testWidgets('a message stays small and clear of the rail', (tester) async {
    // There is no system clipboard in tests.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );
    await pumpApp(tester, size: const Size(900, 600));
    await openPage(tester, 'Apps & files', section: 'Files');

    await tester.tap(find.byTooltip('Copy path'));
    await tester.pumpAndSettle();

    final message = tester.getRect(
      find
          .descendant(
            of: find.byType(SnackBar),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(message.width, 360);
    expect(message.left, greaterThan(tester.getRect(find.text('Batch')).right));
    await closeApp(tester);
  }, variant: _macOS);
}
