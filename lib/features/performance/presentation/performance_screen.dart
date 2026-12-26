import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import 'performance_controller.dart';
import 'widgets/metric_charts.dart';
import 'widgets/process_table.dart';
import 'widgets/sample_table.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({
    super.key,
    required this.serial,
    required this.services,
    required this.picker,
    required this.switcher,
  });

  final String serial;
  final AppServices services;
  final Widget picker;
  final Widget switcher;

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  late final PerformanceController _performance;
  bool _showTable = false;

  @override
  void initState() {
    super.initState();
    _performance = PerformanceController(
      widget.services.performance,
      widget.serial,
    )..start();
  }

  @override
  void dispose() {
    _performance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _performance,
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        _buildHeader(context),
        Expanded(child: _buildContent(context)),
      ],
    ),
  );

  Widget _buildHeader(BuildContext context) {
    final l10n = context.l10n;
    final isPaused = _performance.isPaused;
    return PageHeader(
      picker: widget.picker,
      switcher: widget.switcher,
      actions: [
        HeaderButton(
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _showTable = !_showTable),
            icon: Icon(_showTable ? Icons.show_chart : Icons.table_rows),
            label: Text(_showTable ? l10n.showCharts : l10n.showTable),
          ),
        ),
        HeaderButton(
          child: FilledButton.tonalIcon(
            onPressed: isPaused ? _performance.start : _performance.pause,
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
            label: Text(isPaused ? l10n.resume : l10n.pause),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = context.l10n;
    if (_performance.error case final error?
        when _performance.samples.isEmpty) {
      return StateMessage(
        icon: Icons.error_outline,
        title: describeError(l10n, error),
        action: FilledButton(
          onPressed: _performance.sample,
          child: Text(l10n.retry),
        ),
      );
    }
    if (_performance.samples.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final package = _performance.package;
    return ListView(
      children: [
        // A later failure keeps the last readings on screen.
        if (_performance.error case final error?)
          Text(
            describeError(l10n, error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Text(
          package == null ? l10n.noForegroundApp : l10n.measuringApp(package),
        ),
        const SizedBox(height: AppDimensions.pageGap),
        _buildReadings(),
        const SizedBox(height: AppDimensions.pageGap),
        ProcessTable(processes: _performance.processes),
      ],
    );
  }

  Widget _buildReadings() => _showTable
      ? SampleTable(
          samples: _performance.samples,
          interval: _performance.interval,
        )
      : MetricCharts(
          samples: _performance.samples,
          interval: _performance.interval,
        );
}
