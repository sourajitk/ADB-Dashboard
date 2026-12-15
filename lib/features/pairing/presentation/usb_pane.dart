import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n.dart';
import '../../devices/domain/device.dart';
import '../../devices/presentation/devices_controller.dart';

/// Switches a USB-connected device to adb over Wi-Fi.
class UsbPane extends StatelessWidget {
  const UsbPane({super.key, required this.devices, required this.onSwitch});

  final DevicesController devices;
  final Future<void> Function(String serial) onSwitch;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: devices,
    builder: (context, _) {
      final l10n = context.l10n;
      final usb = devices.devices.where(
        (device) => device.isOnline && device.link == DeviceLink.usb,
      );
      return Column(
        spacing: 12,
        children: [
          Text(l10n.usbHelp, textAlign: TextAlign.center),
          if (usb.isEmpty) Text(l10n.usbNone),
          for (final device in usb)
            FilledButton.icon(
              onPressed: () => onSwitch(device.serial),
              icon: const Icon(Icons.wifi),
              label: Text(l10n.switchDevice(device.name)),
            ),
        ],
      );
    },
  );
}
