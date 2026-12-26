import 'package:material_ui/material_ui.dart';

import '../features/apps/presentation/apps_screen.dart';
import '../features/files/presentation/files_screen.dart';
import '../features/logcat/presentation/logcat_screen.dart';
import '../features/performance/presentation/performance_screen.dart';
import '../shared/l10n.dart';
import '../shared/ticked_segmented_button.dart';
import 'services.dart';

/// The sections of the Apps & files page.
enum LibrarySection { apps, files }

/// The sections of the Monitor page.
enum MonitorSection { logcat, performance }

/// What is installed on a device and what is stored on it.
class AppsAndFilesPage extends StatelessWidget {
  const AppsAndFilesPage({
    super.key,
    required this.serial,
    required this.picker,
    required this.services,
    required this.section,
    required this.onSection,
  });

  final String serial;

  /// Chooses the device.
  final Widget picker;
  final AppServices services;
  final LibrarySection section;
  final ValueChanged<LibrarySection> onSection;

  @override
  Widget build(BuildContext context) {
    final switcher = TickedSegmentedButton<LibrarySection>(
      options: {
        LibrarySection.apps: context.l10n.navApps,
        LibrarySection.files: context.l10n.navFiles,
      },
      selected: section,
      onSelected: onSection,
    );
    return switch (section) {
      LibrarySection.apps => AppsScreen(
        serial: serial,
        picker: picker,
        services: services,
        switcher: switcher,
      ),
      LibrarySection.files => FilesScreen(
        serial: serial,
        picker: picker,
        services: services,
        switcher: switcher,
      ),
    };
  }
}

/// What a device is doing right now.
class MonitorPage extends StatelessWidget {
  const MonitorPage({
    super.key,
    required this.serial,
    required this.picker,
    required this.services,
    required this.section,
    required this.onSection,
  });

  final String serial;

  /// Chooses the device.
  final Widget picker;
  final AppServices services;
  final MonitorSection section;
  final ValueChanged<MonitorSection> onSection;

  @override
  Widget build(BuildContext context) {
    final switcher = TickedSegmentedButton<MonitorSection>(
      options: {
        MonitorSection.logcat: context.l10n.navLogcat,
        MonitorSection.performance: context.l10n.navPerformance,
      },
      selected: section,
      onSelected: onSection,
    );
    return switch (section) {
      MonitorSection.logcat => LogcatScreen(
        serial: serial,
        picker: picker,
        services: services,
        switcher: switcher,
      ),
      MonitorSection.performance => PerformanceScreen(
        serial: serial,
        picker: picker,
        services: services,
        switcher: switcher,
      ),
    };
  }
}
