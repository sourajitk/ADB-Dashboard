import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../core/adb/adb_client.dart';
import '../../../shared/dialogs.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/search_field.dart';
import '../../../shared/ticked_segmented_button.dart';
import '../../pairing/domain/address.dart';
import '../domain/device.dart';
import 'devices_controller.dart';
import 'widgets/device_table.dart';
import 'widgets/nearby_section.dart';
import 'widgets/refresh_button.dart';
import 'widgets/server_footer.dart';
import 'widgets/sideload_status.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({
    super.key,
    required this.controller,
    required this.services,
    required this.onPair,
    required this.onOpen,
  });

  final DevicesController controller;
  final AppServices services;
  final VoidCallback onPair;

  /// Shows one device's overview.
  final ValueChanged<Device> onOpen;

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  String _query = '';
  DeviceLink? _link;

  List<Device> get _filtered => [
    for (final device in widget.controller.devices)
      if ((_link == null || device.link == _link) &&
          '${device.name} ${device.serial} ${device.serialNumber}'
              .toLowerCase()
              .contains(_query))
        device,
  ];

  Future<void> _connectByIp() async {
    final l10n = context.l10n;
    final input = await promptText(
      context,
      title: l10n.connectByIp,
      label: l10n.addressLabel,
      hint: l10n.addressHint,
      action: l10n.connect,
      validate: (value) =>
          normalizeAddress(value) == null ? l10n.addressInvalid : null,
    );
    final address = input == null ? null : normalizeAddress(input);
    if (address != null && mounted) {
      await report(context, widget.controller.connect(address));
    }
  }

  Future<void> _locateAdb() async {
    final path = await widget.services.dialogs.pickFile();
    if (path != null) {
      await widget.services.settings.chooseAdb(path);
      await widget.controller.refresh();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppDimensions.pageGap,
    children: [
      _buildHeader(),
      Expanded(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => _buildContent(),
        ),
      ),
      ServerFooter(
        controller: widget.controller,
        commandLog: widget.services.commandLog,
      ),
    ],
  );

  Widget _buildHeader() {
    final l10n = context.l10n;
    return PageHeader(
      title: l10n.navDevices,
      actions: [
        SizedBox(
          width: AppDimensions.searchWidth,
          child: SearchField(
            hint: l10n.searchDevices,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
        ),
        RefreshButton(onRefresh: widget.controller.refresh),
        HeaderButton(
          child: OutlinedButton.icon(
            onPressed: _connectByIp,
            icon: const Icon(Icons.lan_outlined),
            label: Text(l10n.connectByIp),
          ),
        ),
        HeaderButton(
          child: FilledButton.icon(
            onPressed: widget.onPair,
            icon: const Icon(Icons.qr_code_2),
            label: Text(l10n.pairDevice),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final controller = widget.controller;
    final l10n = context.l10n;
    if (!controller.hasLoaded) {
      return _buildSearching();
    }
    if (controller.error case final error?) {
      return _buildError(error);
    }
    final isEmpty = controller.devices.isEmpty && controller.nearby.isEmpty;
    if (isEmpty && controller.isSearching) {
      return _buildSearching();
    }
    if (isEmpty) {
      return StateMessage(
        icon: Icons.usb,
        title: l10n.noDevicesTitle,
        body: l10n.noDevicesBody,
        action: FilledButton(
          onPressed: widget.onPair,
          child: Text(l10n.pairDevice),
        ),
      );
    }
    return ListView(
      children: [
        SideloadStatus(sideloads: controller.sideloads.values),
        _LinkFilter(
          selected: _link,
          onSelected: (link) => setState(() => _link = link),
        ),
        const SizedBox(height: AppDimensions.pageGap),
        DeviceTable(
          devices: _filtered,
          controller: controller,
          dialogs: widget.services.dialogs,
          onOpen: widget.onOpen,
        ),
        const SizedBox(height: 20),
        NearbySection(controller: controller, onPair: widget.onPair),
      ],
    );
  }

  Widget _buildSearching() => StateMessage.busy(
    title: context.l10n.searchingTitle,
    body: context.l10n.searchingBody,
  );

  Widget _buildError(AdbException error) {
    final l10n = context.l10n;
    final isMissing = error.failure == AdbFailure.notFound;
    return StateMessage(
      icon: Icons.error_outline,
      title: isMissing ? l10n.adbMissingTitle : describeError(l10n, error),
      body: isMissing ? l10n.adbMissingBody : null,
      action: FilledButton(
        onPressed: isMissing ? _locateAdb : widget.controller.refresh,
        child: Text(isMissing ? l10n.locateAdb : l10n.retry),
      ),
    );
  }
}

class _LinkFilter extends StatelessWidget {
  const _LinkFilter({required this.selected, required this.onSelected});

  final DeviceLink? selected;
  final ValueChanged<DeviceLink?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = {
      null: l10n.filterAll,
      DeviceLink.wifi: l10n.filterWifi,
      DeviceLink.usb: l10n.filterUsb,
      DeviceLink.emulator: l10n.filterEmulators,
    };
    // The list would otherwise stretch the segments across the whole page.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TickedSegmentedButton<DeviceLink?>(
        options: options,
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }
}
