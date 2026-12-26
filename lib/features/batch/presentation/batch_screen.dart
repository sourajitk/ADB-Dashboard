import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/adaptive_grid.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../devices/presentation/devices_controller.dart';
import 'batch_controller.dart';
import 'widgets/action_card.dart';
import 'widgets/batch_progress.dart';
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
  final _resultsKey = GlobalKey();
  bool _wasRunning = false;

  BatchController get _batch => widget.services.batch;

  @override
  void initState() {
    super.initState();
    _batch.load().ignore();
    _wasRunning = _batch.isRunning;
    _batch.addListener(_revealResults);
  }

  @override
  void dispose() {
    _batch.removeListener(_revealResults);
    super.dispose();
  }

  /// Scrolls to the results when a run starts, as they can be out of sight
  /// and may ask the user to do something on the phone.
  void _revealResults() {
    final hasStarted = _batch.isRunning && !_wasRunning;
    _wasRunning = _batch.isRunning;
    if (!hasStarted) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final results = _resultsKey.currentContext;
      if (results != null) {
        Scrollable.ensureVisible(
          results,
          duration: MediaQuery.disableAnimationsOf(results)
              ? Duration.zero
              : const Duration(milliseconds: 300),
        ).ignore();
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_batch, widget.devices]),
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        PageHeader(title: context.l10n.navBatch),
        if (_batch.isRunning) BatchProgress(batch: _batch),
        Expanded(
          // Not a lazy list: the results must exist to be scrolled to.
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                // Next to the button that starts a run, not below the fold.
                if (_batch.results.isNotEmpty) ...[
                  ResultsCard(key: _resultsKey, results: _batch.results),
                  const SizedBox(height: AppDimensions.pageGap),
                ],
                SavedCommandsCard(batch: _batch, devices: widget.devices),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
