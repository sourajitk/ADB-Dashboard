import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/adaptive_grid.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../devices/presentation/devices_controller.dart';
import 'batch_controller.dart';
import 'widgets/action_card.dart';
import 'widgets/device_choice_card.dart';
import 'widgets/results_card.dart';
import 'widgets/saved_commands_card.dart';

/// Runs one action on several devices at once.
class BatchScreen extends StatefulWidget {
  const BatchScreen({super.key, required this.services, required this.devices});

  final AppServices services;
  final DevicesController devices;

  @override
  State<BatchScreen> createState() => _BatchScreenState();
}

class _BatchScreenState extends State<BatchScreen> {
  late final BatchController _batch;

  @override
  void initState() {
    super.initState();
    _batch = BatchController(
      apps: widget.services.apps,
      device: widget.services.deviceInfo,
      store: widget.services.savedCommands,
    );
    _batch.load().ignore();
  }

  @override
  void dispose() {
    _batch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_batch, widget.devices]),
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        PageHeader(title: context.l10n.navBatch),
        if (_batch.isRunning) const LinearProgressIndicator(),
        Expanded(
          child: ListView(
            children: [
              AdaptiveGrid(
                // Narrower cards would cut off the four action segments.
                minItemWidth: 560,
                children: [
                  DeviceChoiceCard(
                    batch: _batch,
                    devices: widget.devices.devices,
                  ),
                  ActionCard(
                    batch: _batch,
                    devices: widget.devices.devices,
                    dialogs: widget.services.dialogs,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.pageGap),
              SavedCommandsCard(batch: _batch, devices: widget.devices),
              if (_batch.results.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.pageGap),
                ResultsCard(results: _batch.results),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
