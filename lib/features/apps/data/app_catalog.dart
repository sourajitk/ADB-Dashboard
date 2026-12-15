import 'dart:io';

import '../../../core/adb/adb_client.dart';
import '../domain/app_info.dart';
import 'app_parsers.dart';
import 'app_repository.dart';
import 'device_helper.dart';

/// The installed apps with everything the list shows about them.
final class AppListing {
  const AppListing({
    required this.apps,
    this.running,
    this.hasMetadata = false,
  });

  /// Sorted by the name shown.
  final List<AppInfo> apps;

  /// Packages with a process, or null when the device would not say.
  final Set<String>? running;

  /// False when names, sizes and debuggable flags could not be read.
  final bool hasMetadata;
}

/// Combines the package list with what the helper and the process list add.
/// Only the package list is essential: the rest may fail on its own.
final class AppCatalog {
  const AppCatalog(this._repository, this._helper);

  final AppRepository _repository;
  final DeviceHelper _helper;

  Future<AppListing> list(String serial, {required bool system}) async {
    final metadata = _metadata(serial);
    final processes = running(serial);
    final apps = await _repository.apps(serial, system: system);
    final found = await metadata;
    final described = [
      for (final app in apps) app.describedBy(found[app.packageName]),
    ]..sort(_byName);
    return AppListing(
      apps: List.unmodifiable(described),
      running: await processes,
      hasMetadata: found.isNotEmpty,
    );
  }

  /// Packages whose private data can be read, sorted by name. Empty when the
  /// device would not say.
  Future<List<String>> debuggablePackages(String serial) async {
    final found = await _metadata(serial);
    return [
      for (final MapEntry(:key, :value) in found.entries)
        if (value.isDebuggable) key,
    ]..sort();
  }

  Future<Set<String>?> running(String serial) async {
    try {
      final packages = await _repository.runningPackages(serial);
      // A device always runs something, so nothing means "not reported".
      return packages.isEmpty ? null : packages;
    } on AdbException {
      return null;
    }
  }

  Future<Map<String, AppMetadata>> _metadata(String serial) async {
    try {
      final session = await _helper.open(serial);
      try {
        return parseAppMetadata(await session.run(['info']));
      } finally {
        await session.close();
      }
    } on AdbException {
      return const {};
    } on IOException {
      // The helper could not be written on this computer.
      return const {};
    }
  }

  int _byName(AppInfo a, AppInfo b) {
    final names = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return names != 0 ? names : a.packageName.compareTo(b.packageName);
  }
}
