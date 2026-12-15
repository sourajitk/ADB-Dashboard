import 'package:material_ui/material_ui.dart';

import '../../../../shared/adaptive_grid.dart';
import '../../../../shared/l10n.dart';
import '../../domain/performance.dart';
import '../performance_controller.dart';
import 'metric_chart.dart';

/// One chart per measure, since their scales differ.
class MetricCharts extends StatelessWidget {
  const MetricCharts({
    super.key,
    required this.samples,
    required this.interval,
  });

  final List<PerfSample> samples;
  final Duration interval;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    MetricChart chart(
      String title,
      double? Function(PerfSample) read,
      String Function(double) format, {
      required double minTop,
    }) => MetricChart(
      title: title,
      values: [for (final sample in samples) read(sample)],
      capacity: PerformanceController.capacity,
      interval: interval,
      minTop: minTop,
      format: format,
    );

    return AdaptiveGrid(
      minItemWidth: 260,
      maxColumns: 3,
      children: [
        chart(
          l10n.cpuTitle,
          (s) => s.cpuPercent,
          (v) => l10n.percentValue('${v.round()}'),
          minTop: 100,
        ),
        chart(
          l10n.memoryTitle,
          (s) => s.memoryMb,
          (v) => l10n.megabytesValue('${v.round()}'),
          minTop: 100,
        ),
        chart(
          l10n.fpsTitle,
          (s) => s.framesPerSecond,
          (v) => '${v.round()}',
          minTop: 60,
        ),
      ],
    );
  }
}
