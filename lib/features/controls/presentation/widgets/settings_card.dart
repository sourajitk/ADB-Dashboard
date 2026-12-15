import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../../../shared/section_card.dart';
import '../../data/controls_repository.dart';
import '../../domain/controls.dart';
import '../apply_change.dart';
import '../controls_controller.dart';

/// Switches for display and input settings, each showing its command.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.controls,
    required this.onApply,
  });

  final ControlsController controls;
  final ApplyChange onApply;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.screenInput,
    child: Column(
      children: [
        for (final setting in DeviceSetting.values)
          if (setting != DeviceSetting.batterySaver)
            SettingSwitch(
              setting: setting,
              controls: controls,
              onApply: onApply,
            ),
      ],
    ),
  );
}

class SettingSwitch extends StatelessWidget {
  const SettingSwitch({
    super.key,
    required this.setting,
    required this.controls,
    required this.onApply,
  });

  final DeviceSetting setting;
  final ControlsController controls;
  final ApplyChange onApply;

  String _label(AppLocalizations l10n) => switch (setting) {
    DeviceSetting.darkTheme => l10n.settingDarkTheme,
    DeviceSetting.layoutBounds => l10n.settingLayoutBounds,
    DeviceSetting.showTaps => l10n.settingShowTaps,
    DeviceSetting.stayAwake => l10n.settingStayAwake,
    DeviceSetting.noAnimations => l10n.settingNoAnimations,
    DeviceSetting.batterySaver => l10n.settingBatterySaver,
  };

  @override
  Widget build(BuildContext context) {
    final isOn = controls.settings[setting] ?? false;
    final command = settingCommand(setting, isOn: !isOn);
    return SwitchListTile(
      title: Text(_label(context.l10n)),
      subtitle: Text(command, style: monospace.copyWith(fontSize: 11)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      value: isOn,
      onChanged: controls.isBusy
          ? null
          : (value) => onApply(() => controls.setSetting(setting, isOn: value)),
    );
  }
}
