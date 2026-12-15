import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../../../shared/ticked_segmented_button.dart';
import '../app_settings.dart';
import 'palette_picker.dart';

/// Light or dark theme, color scheme and OLED black.
class AppearanceCard extends StatelessWidget {
  const AppearanceCard({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isAlwaysLight = settings.themeMode == ThemeMode.light;
    return SectionCard(
      title: l10n.appearance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          _buildThemeMode(context),
          PalettePicker(
            selected: settings.palette,
            onSelected: settings.setPalette,
          ),
          SwitchListTile(
            title: Text(l10n.oledBlack),
            subtitle: Text(l10n.oledBlackHelp),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            value: settings.isOled,
            onChanged: isAlwaysLight
                ? null
                : (value) => settings.setOled(value: value),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeMode(BuildContext context) {
    final l10n = context.l10n;
    return TickedSegmentedButton<ThemeMode>(
      options: {
        ThemeMode.system: l10n.themeSystem,
        ThemeMode.light: l10n.themeLight,
        ThemeMode.dark: l10n.themeDark,
      },
      selected: settings.themeMode,
      onSelected: settings.setThemeMode,
    );
  }
}
