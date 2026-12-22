import 'dart:async';

import 'package:adb_dashboard/features/about/app_updates.dart';
import 'package:adb_dashboard/features/tools/domain/tool.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

void main() {
  Future<AppUpdates> check(String answer) async {
    final updates = AppUpdates((_) async => answer, current: '1.0.3');
    await updates.check();
    return updates;
  }

  test('finds a newer version, comparing numbers and not text', () async {
    final updates = await check('{"tag_name": "v1.0.10"}');
    expect(updates.status, AppUpdateStatus.available);
    expect(updates.newVersion, '1.0.10');
  });

  test('is up to date with the same or an older release', () async {
    for (final tag in ['v1.0.3', 'v1.0.2']) {
      final updates = await check('{"tag_name": "$tag"}');
      expect(updates.status, AppUpdateStatus.upToDate, reason: tag);
      expect(updates.newVersion, isNull);
    }
  });

  test('reports an answer it cannot use', () async {
    for (final answer in [
      '<html>',
      '[]',
      '{}',
      '{"tag_name": 2}',
      '{"tag_name": "v9/../../other"}',
    ]) {
      final updates = await check(answer);
      expect(updates.status, AppUpdateStatus.failed, reason: answer);
    }
  });

  test('reports being offline, and can be tried again', () async {
    var isOnline = false;
    final updates = AppUpdates((_) async {
      if (!isOnline) {
        throw const ToolException(ToolFailure.network);
      }
      return '{"tag_name": "v1.0.3"}';
    }, current: '1.0.3');
    await updates.check();
    expect(updates.status, AppUpdateStatus.failed);
    isOnline = true;
    await updates.check();
    expect(updates.status, AppUpdateStatus.upToDate);
  });

  test('asks this app’s GitHub releases, once at a time', () async {
    final asked = <Uri>[];
    final answer = Completer<String>();
    final updates = AppUpdates((url) {
      asked.add(url);
      return answer.future;
    });
    final checks = [updates.check(), updates.check()];
    answer.complete('{"tag_name": "v0.1.0"}');
    await Future.wait(checks);
    expect(asked, [
      Uri.parse(
        'https://api.github.com/repos/sourajitk/ADB-Dashboard/releases/latest',
      ),
    ]);
  });

  testWidgets('offers the page of a newer version', (tester) async {
    final links = RecordingLinkOpener();
    var checks = 0;
    await pumpApp(
      tester,
      size: const Size(1280, 2400),
      links: links,
      appUpdates: AppUpdates((_) async {
        checks++;
        return '{"tag_name": "v99.0.0"}';
      }),
    );
    await openPage(tester, 'Settings');
    expect(checks, 0, reason: 'only checks when asked');

    await tester.tap(find.text('Check for app updates'));
    await tester.pumpAndSettle();
    expect(find.text('Version 99.0.0 is available'), findsOneWidget);

    await tester.tap(find.text('Get the update'));
    await tester.pump();
    expect(links.opened, [
      Uri.parse(
        'https://github.com/sourajitk/ADB-Dashboard/releases/tag/v99.0.0',
      ),
    ]);
    await closeApp(tester);
  });
}
