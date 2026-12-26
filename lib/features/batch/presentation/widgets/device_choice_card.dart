import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../../devices/domain/device.dart';
import '../../../devices/presentation/widgets/device_label.dart';
import '../batch_controller.dart';

class DeviceChoiceCard extends StatelessWidget {
  const DeviceChoiceCard({
    super.key,
    required this.batch,
    required this.devices,
  });

  final BatchController batch;
  final List<Device> devices;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.chooseDevices,
    child: Column(
      children: [
        if (devices.isEmpty) Text(context.l10n.noDeviceTitle),
        for (final device in devices)
          CheckboxListTile(
            key: ValueKey(device.serial),
            title: Text(deviceLabel(context.l10n, device)),
            subtitle: Text(
              device.serialNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            controlAffinity: ListTileControlAffinity.leading,
            value: batch.isSelected(device),
            // Devices that cannot run commands stay listed but disabled.
            onChanged: device.isOnline && !batch.isRunning
                ? (_) => batch.toggle(device)
                : null,
          ),
      ],
    ),
  );
}
