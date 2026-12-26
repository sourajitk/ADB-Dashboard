import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/adaptive_grid.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../controls/presentation/controls_section.dart';
import '../../devices/presentation/devices_controller.dart';
import 'overview_controller.dart';
import 'widgets/info_cards.dart';
import 'widgets/log_preview.dart';
import 'widgets/overview_actions.dart';
import 'widgets/quick_shell.dart';
import 'widgets/recording_status.dart';
import 'widgets/transfer_card.dart';

/// One device at a glance, with the actions used most.
class OverviewScreen extends StatefulWidget {
  const OverviewScreen({
    super.key,
    required this.serial,
    required this.picker,
    required this.services,
    required this.devices,
    required this.onOpenLogcat,
  });

  final String serial;

  /// Chooses the device.
  final Widget picker;
  final AppServices services;
  final DevicesController devices;
  final VoidCallback onOpenLogcat;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  late final OverviewController _overview;

  @override
  void initState() {
    super.initState();
    final services = widget.services;
    _overview = OverviewController(
      widget.serial,
      device: services.deviceInfo,
      installer: services.installer,
      files: services.files,
      mirror: services.mirror,
    );
    _overview.load().ignore();
  }

  @override
  void dispose() {
    _overview.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _overview,
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        _buildHeader(),
        if (_overview.isBusy || _overview.isLoading)
          const LinearProgressIndicator(),
        Expanded(child: _buildContent()),
      ],
    ),
  );

  /// With the state of a recording, which adds its own gap when shown.
  Widget _buildHeader() => Column(
    children: [
      PageHeader(
        title: context.l10n.navOverview,
        picker: widget.picker,
        actions: overviewActions(
          context,
          overview: _overview,
          services: widget.services,
          devices: widget.devices,
        ),
      ),
      RecordingStatus(
        recorder: widget.services.recorder,
        serial: widget.serial,
      ),
    ],
  );

  Widget _buildContent() {
    if (_overview.error case final error?) {
      return StateMessage(
        icon: Icons.error_outline,
        title: describeError(context.l10n, error),
        action: FilledButton(
          onPressed: _overview.load,
          child: Text(context.l10n.retry),
        ),
      );
    }
    // Not a lazy list: scrolling must not discard what was typed into a form.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.pageGap,
        children: [
          InfoCards(info: _overview.info),
          AdaptiveGrid(
            minItemWidth: 360,
            children: [
              TransferCard(
                overview: _overview,
                dialogs: widget.services.dialogs,
              ),
              QuickShell(overview: _overview),
            ],
          ),
          ControlsSection(
            serial: widget.serial,
            services: widget.services,
            onChanged: () => _overview.load().ignore(),
          ),
          LogPreview(
            serial: widget.serial,
            adb: widget.services.adb,
            onOpen: widget.onOpenLogcat,
          ),
        ],
      ),
    );
  }
}
