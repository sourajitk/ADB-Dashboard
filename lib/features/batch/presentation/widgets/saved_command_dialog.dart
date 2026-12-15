import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../domain/batch.dart';

/// Asks for a name and a command. Returns null when cancelled.
Future<SavedCommand?> showSavedCommandDialog(BuildContext context) =>
    showDialog<SavedCommand>(
      context: context,
      builder: (context) => const _SavedCommandDialog(),
    );

class _SavedCommandDialog extends StatefulWidget {
  const _SavedCommandDialog();

  @override
  State<_SavedCommandDialog> createState() => _SavedCommandDialogState();
}

class _SavedCommandDialogState extends State<_SavedCommandDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _command = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _command.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.pop(
        context,
        SavedCommand(name: _name.text.trim(), command: _command.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? required(String? value) =>
        (value?.trim() ?? '').isEmpty ? l10n.fieldRequired : null;

    return AlertDialog(
      title: Text(l10n.newSavedCommand),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.commandName),
                validator: required,
              ),
              TextFormField(
                controller: _command,
                decoration: InputDecoration(labelText: l10n.commandLabel),
                validator: required,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}
