import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../apply_change.dart';
import '../controls_controller.dart';

/// Overrides the resolution and density.
class DisplayForm extends StatefulWidget {
  const DisplayForm({super.key, required this.controls, required this.onApply});

  final ControlsController controls;
  final ApplyChange onApply;

  @override
  State<DisplayForm> createState() => _DisplayFormState();
}

class _DisplayFormState extends State<DisplayForm> {
  static final RegExp _resolution = RegExp(r'^\d{2,5}x\d{2,5}$');

  final _form = GlobalKey<FormState>();
  late final TextEditingController _size;
  late final TextEditingController _density;

  @override
  void initState() {
    super.initState();
    _size = TextEditingController(text: widget.controls.resolution);
    _density = TextEditingController(text: widget.controls.density?.toString());
  }

  @override
  void dispose() {
    _size.dispose();
    _density.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_form.currentState?.validate() ?? false) {
      await widget.onApply(
        () => widget.controls.setDisplay(
          _size.text.trim(),
          int.parse(_density.text.trim()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy = widget.controls.isBusy;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          _buildFields(context),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: isBusy ? null : _submit,
                child: Text(l10n.apply),
              ),
              OutlinedButton(
                onPressed: isBusy
                    ? null
                    : () => widget.onApply(widget.controls.resetDisplay),
                child: Text(l10n.reset),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFields(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: TextFormField(
            controller: _size,
            decoration: InputDecoration(labelText: l10n.resolutionLabel),
            validator: (value) => _resolution.hasMatch(value?.trim() ?? '')
                ? null
                : l10n.resolutionInvalid,
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: _density,
            decoration: InputDecoration(labelText: l10n.densityLabel),
            keyboardType: TextInputType.number,
            validator: (value) {
              final density = int.tryParse(value?.trim() ?? '');
              return density != null && density >= 72 && density <= 1000
                  ? null
                  : l10n.densityInvalid;
            },
          ),
        ),
      ],
    );
  }
}
