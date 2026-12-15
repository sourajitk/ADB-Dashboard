import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../domain/controls.dart';
import '../apply_change.dart';
import '../controls_controller.dart';
import 'battery_form.dart';
import 'display_form.dart';
import 'settings_card.dart';

/// Pretends to be a different screen or battery state.
class SimulateCard extends StatelessWidget {
  const SimulateCard({
    super.key,
    required this.controls,
    required this.onApply,
  });

  final ControlsController controls;
  final ApplyChange onApply;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.simulate,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        DisplayForm(
          // Rebuilds the fields when the device reports new values.
          key: ValueKey((controls.resolution, controls.density)),
          controls: controls,
          onApply: onApply,
        ),
        const Divider(),
        BatteryForm(controls: controls, onApply: onApply),
        SettingSwitch(
          setting: DeviceSetting.batterySaver,
          controls: controls,
          onApply: onApply,
        ),
      ],
    ),
  );
}
