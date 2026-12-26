import 'package:material_ui/material_ui.dart';

import '../features/devices/domain/device.dart';
import '../features/devices/presentation/devices_controller.dart';
import 'l10n.dart';
import 'page_layout.dart';

/// Shows a per-device page for the selected device, and hands it a picker for
/// its header.
/// The page is recreated when the device changes.
class DeviceGate extends StatelessWidget {
  const DeviceGate({
    super.key,
    required this.controller,
    required this.builder,
  });

  final DevicesController controller;
  final Widget Function(String serial, Widget picker) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final selected = controller.selected;
      if (selected == null) {
        return StateMessage(
          icon: Icons.phonelink_off,
          title: context.l10n.noDeviceTitle,
          body: context.l10n.noDeviceBody,
        );
      }
      return KeyedSubtree(
        key: ValueKey(selected.serial),
        child: builder(
          selected.serial,
          _DevicePicker(controller: controller, selected: selected),
        ),
      );
    },
  );
}

class _DevicePicker extends StatelessWidget {
  const _DevicePicker({required this.controller, required this.selected});

  final DevicesController controller;
  final Device selected;

  @override
  Widget build(BuildContext context) => DropdownMenu<String>(
    label: Text(context.l10n.deviceLabel),
    initialSelection: selected.serial,
    requestFocusOnTap: false,
    onSelected: (serial) {
      if (serial != null) {
        controller.select(serial);
      }
    },
    dropdownMenuEntries: [
      for (final device in controller.devices)
        if (device.isOnline)
          DropdownMenuEntry(value: device.serial, label: device.name),
    ],
  );
}
