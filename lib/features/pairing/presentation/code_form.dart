import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n.dart';
import '../domain/address.dart';

/// Manual entry of what the phone's pairing-code screen shows.
class CodeForm extends StatefulWidget {
  const CodeForm({super.key, required this.onSubmit});

  final Future<void> Function(String address, String code) onSubmit;

  @override
  State<CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends State<CodeForm> {
  final _form = GlobalKey<FormState>();
  final _ip = TextEditingController();
  final _port = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _ip.dispose();
    _port.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_form.currentState?.validate() ?? false) {
      await widget.onSubmit(
        '${_ip.text.trim()}:${_port.text.trim()}',
        _code.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget field(
      TextEditingController controller,
      String label,
      bool Function(String) isValid,
      String error,
    ) => TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (value) => isValid(value?.trim() ?? '') ? null : error,
      onFieldSubmitted: (_) => _submit(),
    );

    return Form(
      key: _form,
      child: Column(
        spacing: 16,
        children: [
          Text(l10n.codeHelp, textAlign: TextAlign.center),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                flex: 2,
                child: field(_ip, l10n.ipLabel, isValidHost, l10n.ipInvalid),
              ),
              Expanded(
                child: field(
                  _port,
                  l10n.portLabel,
                  isValidPort,
                  l10n.portInvalid,
                ),
              ),
            ],
          ),
          field(_code, l10n.codeLabel, isValidPairingCode, l10n.codeInvalid),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.link),
            label: Text(l10n.pairAndConnect),
          ),
        ],
      ),
    );
  }
}
