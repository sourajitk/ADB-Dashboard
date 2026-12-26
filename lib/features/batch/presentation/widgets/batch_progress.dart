import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../batch_controller.dart';

/// How far a run is on all devices together.
class BatchProgress extends StatelessWidget {
  const BatchProgress({super.key, required this.batch});

  final BatchController batch;

  @override
  Widget build(BuildContext context) {
    final fraction = batch.fraction;
    final bar = LinearProgressIndicator(value: fraction);
    if (fraction == null) {
      return bar;
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(child: bar),
        Text(
          context.l10n.batchProgress(
            wholePercent(fraction),
            batch.finishedCount,
            batch.results.length,
          ),
        ),
      ],
    );
  }
}
