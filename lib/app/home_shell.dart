import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../features/batch/presentation/batch_screen.dart';
import '../features/devices/domain/device.dart';
import '../features/devices/presentation/devices_controller.dart';
import '../features/devices/presentation/devices_screen.dart';
import '../features/overview/presentation/overview_screen.dart';
import '../features/pairing/presentation/guide_dialog.dart';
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

  /// True while the first-launch guide is due or open. Devices are not looked
  /// for until it closes, so that the user first gets the tools they need and
  /// nothing appears behind the dialog.
  late bool _isWelcoming;

  @override
  void initState() {
    super.initState();
    _devices = DevicesController(widget.services.devices);
    _isWelcoming = widget.services.settings.isGuideDue;
    if (!_isWelcoming) {
      _devices.start();
    }
    // A dialog cannot be shown while the first frame is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_welcome());
      }
    });
  }

  @override
  void dispose() {
    _devices.dispose();
    super.dispose();
  }

  /// Opens the Overview of the device that connected, if the user asks to.
  Future<void> _pair() async {
    final device = await showPairingDialog(context, _devices, widget.services);
    if (device != null && mounted) {
      _openDevice(device);
    }
  }

  /// Shows the guide on the first launch only, even if it is closed by
  /// quitting.
  Future<void> _welcome() async {
    if (!_isWelcoming) {
      return;
    }
    await widget.services.settings.markGuideSeen();
    if (!mounted) {
      return;
    }
    final pair = await showPairingGuide(context, widget.services.tools);
    if (!mounted) {
      return;
    }
    setState(() => _isWelcoming = false);
    _devices.start();
    if (pair) {
      await _pair();
    }
  }

  Future<void> _showGuide() async {
    final pair = await showPairingGuide(context, widget.services.tools);
    if (pair && mounted) {
      await _pair();
    }
  }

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
    if (_isWelcoming) {
      return const SizedBox.shrink();
    }
    final services = widget.services;
    Widget forDevice(Widget Function(String serial, Widget picker) builder) =>
        DeviceGate(controller: _devices, builder: builder);
    return switch (_page) {
      AppPage.devices => DevicesScreen(
        controller: _devices,
        services: services,
        onPair: _pair,
        onOpen: _openDevice,
      ),
      AppPage.overview => forDevice(
        (serial, picker) => OverviewScreen(
          serial: serial,
          picker: picker,
          services: services,
          devices: _devices,
          onOpenLogcat: _openLogcat,
        ),
      ),
      AppPage.appsAndFiles => forDevice(
        (serial, picker) => AppsAndFilesPage(
          serial: serial,
          picker: picker,
          services: services,
          section: _library,
          onSection: (section) => setState(() => _library = section),
        ),
      ),
      AppPage.monitor => forDevice(
        (serial, picker) => MonitorPage(
          serial: serial,
          picker: picker,
          services: services,
          section: _monitor,
          onSection: (section) => setState(() => _monitor = section),
        ),
      ),
      AppPage.batch => BatchScreen(services: services, devices: _devices),
      AppPage.settings => SettingsScreen(
        services: services,
        onShowGuide: () => unawaited(_showGuide()),
      ),
    };
  }
}
