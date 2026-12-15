import 'package:material_ui/material_ui.dart';

import '../features/batch/presentation/batch_screen.dart';
import '../features/devices/domain/device.dart';
import '../features/devices/presentation/devices_controller.dart';
import '../features/devices/presentation/devices_screen.dart';
import '../features/overview/presentation/overview_screen.dart';
import '../features/pairing/presentation/pairing_dialog.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../shared/device_gate.dart';
import 'app_rail.dart';
import 'paired_pages.dart';
import 'services.dart';

/// The navigation rail and the page it selects.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.services});

  final AppServices services;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final DevicesController _devices;
  AppPage _page = AppPage.devices;
  LibrarySection _library = LibrarySection.apps;
  MonitorSection _monitor = MonitorSection.logcat;

  @override
  void initState() {
    super.initState();
    _devices = DevicesController(widget.services.devices)..start();
  }

  @override
  void dispose() {
    _devices.dispose();
    super.dispose();
  }

  void _pair() => showPairingDialog(context, _devices, widget.services);

  void _show(AppPage page) => setState(() => _page = page);

  void _openLogcat() => setState(() {
    _monitor = MonitorSection.logcat;
    _page = AppPage.monitor;
  });

  void _openDevice(Device device) {
    _devices.select(device.serial);
    _show(AppPage.overview);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Row(
      children: [
        AppRail(selected: _page, onSelected: _show),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _buildPage(),
          ),
        ),
      ],
    ),
  );

  Widget _buildPage() {
    final services = widget.services;
    Widget forDevice(Widget Function(String serial) builder) =>
        DeviceGate(controller: _devices, builder: builder);
    return switch (_page) {
      AppPage.devices => DevicesScreen(
        controller: _devices,
        services: services,
        onPair: _pair,
        onOpen: _openDevice,
      ),
      AppPage.overview => forDevice(
        (serial) => OverviewScreen(
          serial: serial,
          services: services,
          devices: _devices,
          onOpenLogcat: _openLogcat,
        ),
      ),
      AppPage.appsAndFiles => forDevice(
        (serial) => AppsAndFilesPage(
          serial: serial,
          services: services,
          section: _library,
          onSection: (section) => setState(() => _library = section),
        ),
      ),
      AppPage.monitor => forDevice(
        (serial) => MonitorPage(
          serial: serial,
          services: services,
          section: _monitor,
          onSection: (section) => setState(() => _monitor = section),
        ),
      ),
      AppPage.batch => BatchScreen(services: services, devices: _devices),
      AppPage.settings => SettingsScreen(services: services),
    };
  }
}
