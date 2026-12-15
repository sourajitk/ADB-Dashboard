import 'dart:io';

import 'package:flutter/services.dart';

/// Copies the bundled device helper to a real file, which adb needs in order
/// to push it.
Future<String> extractDeviceHelper(Directory cache) async {
  final data = await rootBundle.load('assets/app_helper.jar');
  final file = File('${cache.path}/app_helper.jar');
  await file.parent.create(recursive: true);
  await file.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  return file.path;
}
