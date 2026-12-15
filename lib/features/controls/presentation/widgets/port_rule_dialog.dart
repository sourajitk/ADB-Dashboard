import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/ticked_segmented_button.dart';
import '../../domain/controls.dart';

/// Asks for a new port rule. Returns null when cancelled.
Future<PortRule?> showPortRuleDialog(BuildContext context) =>
    showDialog<PortRule>(
      context: context,
      builder: (context) => const _PortRuleDialog(),
    );

class _PortRuleDialog extends StatefulWidget {
  const _PortRuleDialog();

  @override
  State<_PortRuleDialog> createState() => _PortRuleDialogState();
}

class _PortRuleDialogState extends State<_PortRuleDialog> {
  final _form = GlobalKey<FormState>();
  final _from = TextEditingController();
  final _to = TextEditingController();
  bool _isReverse = true;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.pop(
        context,
        PortRule(
          isReverse: _isReverse,
          from: _from.text.trim(),
          to: _to.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addRule),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              _buildDirection(context),
              _buildSocket(context, _from, l10n.fromLabel),
              _buildSocket(context, _to, l10n.toLabel),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.add)),
      ],
    );
  }

  Widget _buildDirection(BuildContext context) => TickedSegmentedButton<bool>(
    options: {true: context.l10n.toComputer, false: context.l10n.toDevice},
    selected: _isReverse,
    onSelected: (isReverse) => setState(() => _isReverse = isReverse),
  );

  Widget _buildSocket(
    BuildContext context,
    TextEditingController controller,
    String label,
  ) => TextFormField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      hintText: context.l10n.socketHint,
    ),
    validator: (value) =>
        isValidSocket(value?.trim() ?? '') ? null : context.l10n.socketInvalid,
    onFieldSubmitted: (_) => _submit(),
  );
}
