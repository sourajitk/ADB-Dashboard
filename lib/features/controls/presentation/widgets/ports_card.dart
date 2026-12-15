import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../domain/controls.dart';
import '../apply_change.dart';
import '../controls_controller.dart';
import 'port_rule_dialog.dart';

class PortsCard extends StatelessWidget {
  const PortsCard({super.key, required this.controls, required this.onApply});

  final ControlsController controls;
  final ApplyChange onApply;

  Future<void> _add(BuildContext context) async {
    final rule = await showPortRuleDialog(context);
    if (rule != null) {
      await onApply(() => controls.addRule(rule));
    }
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.portForwarding,
    trailing: FilledButton.tonalIcon(
      onPressed: controls.isBusy ? null : () => _add(context),
      icon: const Icon(Icons.add),
      label: Text(context.l10n.addRule),
    ),
    child: controls.rules.isEmpty
        ? Text(context.l10n.noRules)
        : _buildTable(context),
  );

  Widget _buildTable(BuildContext context) {
    final l10n = context.l10n;
    DataColumn column(String label) => DataColumn(label: Text(label));
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: DataTable(
            horizontalMargin: 8,
            columns: [
              column(l10n.directionLabel),
              column(l10n.fromLabel),
              column(l10n.toLabel),
              column(l10n.columnAction),
            ],
            rows: [for (final rule in controls.rules) _row(context, rule)],
          ),
        ),
      ),
    );
  }

  DataRow _row(BuildContext context, PortRule rule) {
    final l10n = context.l10n;
    return DataRow(
      cells: [
        DataCell(Text(rule.isReverse ? l10n.toComputer : l10n.toDevice)),
        DataCell(Text(rule.from)),
        DataCell(Text(rule.to)),
        DataCell(
          IconButton(
            tooltip: l10n.removeRuleFor(rule.from),
            icon: const Icon(Icons.delete_outline),
            onPressed: controls.isBusy
                ? null
                : () => onApply(() => controls.removeRule(rule)),
          ),
        ),
      ],
    );
  }
}
