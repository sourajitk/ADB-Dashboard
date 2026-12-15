import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../domain/performance.dart';

/// The charted values as text, newest first.
class SampleTable extends StatelessWidget {
  const SampleTable({super.key, required this.samples, required this.interval});

  final List<PerfSample> samples;
  final Duration interval;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    DataColumn column(String label) => DataColumn(label: Text(label));
    String show(double? value) => value == null ? '–' : '${value.round()}';
    return SectionCard(
      title: l10n.showTable,
      child: SizedBox(
        height: 240,
        child: SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            child: DataTable(
              horizontalMargin: 8,
              columns: [
                column(l10n.columnTime),
                column('${l10n.cpuTitle} (%)'),
                column('${l10n.memoryTitle} (MB)'),
                column(l10n.fpsTitle),
              ],
              rows: [
                for (final (age, sample) in samples.reversed.indexed)
                  DataRow(
                    cells: [
                      DataCell(Text(l10n.secondsAgo(age * interval.inSeconds))),
                      DataCell(Text(show(sample.cpuPercent))),
                      DataCell(Text(show(sample.memoryMb))),
                      DataCell(Text(show(sample.framesPerSecond))),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
