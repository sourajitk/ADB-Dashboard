import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/atomic_write.dart';

/// Copies the bundled device helper to a real file, which adb needs in order
/// to push it. A copy that is already right is left alone, as another use may
/// be pushing it at this moment.
Future<String> extractDeviceHelper(Directory cache) async {
  final data = await rootBundle.load('assets/app_helper.jar');
  final file = File('${cache.path}/app_helper.jar');
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  if (!file.existsSync() || !listEquals(await file.readAsBytes(), bytes)) {
    await writeAtomically(file, bytes);
  }
  return file.path;
}
