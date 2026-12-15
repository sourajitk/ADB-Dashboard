import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../apply_change.dart';
import '../controls_controller.dart';

/// Makes the device report a fake battery level.
class BatteryForm extends StatefulWidget {
  const BatteryForm({super.key, required this.controls, required this.onApply});

  final ControlsController controls;
  final ApplyChange onApply;

  @override
  State<BatteryForm> createState() => _BatteryFormState();
}

class _BatteryFormState extends State<BatteryForm> {
  double _level = 15;
  bool _isUnplugged = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controls = widget.controls;
    final level = _level.round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(l10n.batteryLevelLabel(level)),
        Slider(
          value: _level,
          // The default track color is the same as the card behind it.
          inactiveColor: Theme.of(context).colorScheme.outlineVariant,
          max: 100,
          divisions: 100,
          label: l10n.percentValue('$level'),
          onChanged: (value) => setState(() => _level = value),
        ),
        CheckboxListTile(
          title: Text(l10n.unplugged),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          controlAffinity: ListTileControlAffinity.leading,
          value: _isUnplugged,
          onChanged: (value) =>
              setState(() => _isUnplugged = value ?? _isUnplugged),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonal(
              onPressed: controls.isBusy
                  ? null
                  : () => widget.onApply(
                      () => controls.fakeBattery(
                        level: level,
                        isUnplugged: _isUnplugged,
                      ),
                    ),
              child: Text(l10n.applyBattery),
            ),
            OutlinedButton(
              onPressed: controls.isBusy
                  ? null
                  : () => widget.onApply(controls.resetBattery),
              child: Text(l10n.restoreBattery),
            ),
          ],
        ),
      ],
    );
  }
}
