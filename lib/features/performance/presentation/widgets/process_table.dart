import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../domain/performance.dart';

/// The processes using the most processor time.
class ProcessTable extends StatelessWidget {
  const ProcessTable({super.key, required this.processes});

  final List<ProcessUsage> processes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    DataColumn column(String label) => DataColumn(label: Text(label));
    return SectionCard(
      title: l10n.topProcesses,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              horizontalMargin: 8,
              columns: [
                column(l10n.columnProcess),
                column(l10n.columnPid),
                column('${l10n.cpuTitle} (%)'),
                column(l10n.columnMemory),
              ],
              rows: [
                for (final process in processes)
                  DataRow(
                    key: ValueKey(process.pid),
                    cells: [
                      DataCell(Text(process.name)),
                      DataCell(Text('${process.pid}')),
                      DataCell(Text(process.cpuPercent.toStringAsFixed(1))),
                      DataCell(Text(process.memory)),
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
