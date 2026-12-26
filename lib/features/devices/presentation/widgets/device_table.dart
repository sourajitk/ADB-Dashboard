import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/dialogs.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../domain/device.dart';
import '../devices_controller.dart';
import 'device_label.dart';
import 'serial_cell.dart';
import 'status_chip.dart';

class DeviceTable extends StatelessWidget {
  const DeviceTable({
    super.key,
    required this.devices,
    required this.controller,
    required this.dialogs,
    required this.onOpen,
  });

  final List<Device> devices;
  final DevicesController controller;
  final FileDialogs dialogs;
  final ValueChanged<Device> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (devices.isEmpty) {
      return Text(l10n.noMatches);
    }
    DataColumn column(String label) => DataColumn(label: Text(label));
    return Card.filled(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              columnSpacing: 16,
              dataRowMaxHeight: 72,
              // Only the name cell is tappable; rows are not selectable.
              showCheckboxColumn: false,
              dataRowMinHeight: 64,
              columns: [
                column(l10n.columnDevice),
                DataColumn(
                  label: Padding(
                    padding: SerialCell.inset,
                    child: Text(l10n.columnSerial),
                  ),
                ),
                column(l10n.columnLink),
                column(l10n.columnStatus),
                column(l10n.columnAction),
              ],
              rows: [
                for (final device in devices)
                  _row(context, device, _serialWidth(constraints.maxWidth)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Gives the serial whatever room the other columns leave.
  double _serialWidth(double tableWidth) => math.max(160, tableWidth - 664);

  DataRow _row(BuildContext context, Device device, double serialWidth) {
    final l10n = context.l10n;
    final link = switch (device.link) {
      DeviceLink.wifi => l10n.filterWifi,
      DeviceLink.usb => l10n.filterUsb,
      DeviceLink.emulator => l10n.linkEmulator,
    };
    return DataRow(
      key: ValueKey(device.serial),
      cells: [
        DataCell(
          _DeviceName(device: device),
          onTap: device.isOnline ? () => onOpen(device) : null,
        ),
        DataCell(SerialCell(device.serialNumber, maxWidth: serialWidth)),
        DataCell(Text(link)),
        DataCell(StatusChip(state: device.state)),
        DataCell(
          SizedBox(
            width: AppDimensions.cellButtonWidth,
            child: _DeviceAction(
              device: device,
              controller: controller,
              dialogs: dialogs,
            ),
          ),
        ),
      ],
    );
  }
}

class _DeviceName extends StatelessWidget {
  const _DeviceName({required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final version = device.androidVersion;
    final api = device.apiLevel;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: appRadius,
          ),
          child: SizedBox.square(
            dimension: AppDimensions.controlHeight,
            child: Icon(
              deviceIcon(device),
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              deviceLabel(context.l10n, device),
              style: theme.textTheme.titleSmall,
            ),
            if (version != null && api != null)
              Text(
                context.l10n.androidVersion(version, api),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ],
    );
  }
}

String _fileName(String path) => path.split(RegExp(r'[/\\]')).last;

class _DeviceAction extends StatelessWidget {
  const _DeviceAction({
    required this.device,
    required this.controller,
    required this.dialogs,
  });

  final Device device;
  final DevicesController controller;
  final FileDialogs dialogs;

  void _explain(BuildContext context) {
    final l10n = context.l10n;
    final (title, body) = switch (device.state) {
      DeviceState.unauthorized => (
        l10n.fixUnauthorizedTitle,
        l10n.fixUnauthorizedBody,
      ),
      DeviceState.offline => (l10n.fixOfflineTitle, l10n.fixOfflineBody),
      DeviceState.noPermissions => (
        l10n.fixPermissionsTitle,
        l10n.fixPermissionsBody,
      ),
      _ => (l10n.fixOtherTitle, l10n.fixOtherBody),
    };
    showMessage(context, title: title, body: body).ignore();
  }

  Future<void> _rebootToAndroid(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.rebootToAndroidTitle(device.name),
      body: l10n.rebootToAndroidBody,
      action: l10n.reboot,
    );
    if (confirmed && context.mounted) {
      await report(context, controller.reboot(device));
    }
  }

  /// Asks for an update package, then for confirmation, then sends it.
  Future<void> _sideload(BuildContext context) async {
    final path = await dialogs.pickFile(extensions: ['zip']);
    if (path == null || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.sideloadTitle(_fileName(path), device.name),
      body: l10n.sideloadBody,
      action: l10n.sideloadAction,
    );
    if (confirmed && context.mounted) {
      await report(
        context,
        controller.sideload(device, path),
        success: l10n.sideloadSent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWifi = device.link == DeviceLink.wifi;
    if (device.state == DeviceState.offline && isWifi) {
      return FilledButton.tonal(
        onPressed: () => report(context, controller.connect(device.serial)),
        child: Text(l10n.reconnect),
      );
    }
    if (device.state == DeviceState.sideload) {
      return FilledButton.tonal(
        onPressed: controller.sideloads.containsKey(device.serial)
            ? null
            : () => _sideload(context),
        child: Text(l10n.sideloadAction),
      );
    }
    if (device.state == DeviceState.recovery) {
      return FilledButton.tonal(
        onPressed: () => _rebootToAndroid(context),
        child: Text(l10n.reboot),
      );
    }
    if (!device.isOnline) {
      return FilledButton.tonal(
        onPressed: () => _explain(context),
        child: Text(l10n.howToFix),
      );
    }
    return switch (device.link) {
      DeviceLink.wifi => FilledButton.tonal(
        onPressed: () => report(context, controller.disconnect(device)),
        child: Text(l10n.disconnect),
      ),
      DeviceLink.usb => FilledButton.tonal(
        onPressed: () => report(context, controller.switchToWifi(device)),
        child: Text(l10n.goWireless),
      ),
      DeviceLink.emulator => const SizedBox.shrink(),
    };
  }
}
