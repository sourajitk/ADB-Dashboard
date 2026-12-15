import 'package:material_ui/material_ui.dart';

import '../shared/l10n.dart';
import 'dimensions.dart';

/// The pages of the app. Settings is last because the rail pins it to the
/// bottom, apart from the destinations listed above it.
enum AppPage { devices, overview, appsAndFiles, monitor, batch, settings }

/// The navigation rail on the left of every page.
class AppRail extends StatelessWidget {
  const AppRail({super.key, required this.selected, required this.onSelected});

  final AppPage selected;
  final ValueChanged<AppPage> onSelected;

  static const double _width = 96;
  static const double _iconSize = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    NavigationRailDestination destination(IconData icon, String label) =>
        NavigationRailDestination(icon: Icon(icon), label: Text(label));

    return NavigationRail(
      minWidth: _width,
      selectedIndex: selected == AppPage.settings ? null : selected.index,
      onDestinationSelected: (index) => onSelected(AppPage.values[index]),
      labelType: NavigationRailLabelType.all,
      // Large text can make the destinations taller than the smallest window.
      scrollable: true,
      trailingAtBottom: true,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Image.asset(
          'assets/app_icon.png',
          width: _iconSize,
          height: _iconSize,
          excludeFromSemantics: true,
        ),
      ),
      destinations: [
        destination(Icons.devices, l10n.navDevices),
        destination(Icons.smartphone, l10n.navOverview),
        destination(Icons.apps, l10n.navAppsAndFiles),
        destination(Icons.show_chart, l10n.navMonitor),
        destination(Icons.library_add_check_outlined, l10n.navBatch),
      ],
      trailing: _SettingsButton(
        isSelected: selected == AppPage.settings,
        onPressed: () => onSelected(AppPage.settings),
      ),
    );
  }
}

/// Settings, drawn like a destination but kept at the bottom of the rail.
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.isSelected, required this.onPressed});

  final bool isSelected;
  final VoidCallback onPressed;

  static const Size _indicator = Size(56, 32);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isSelected ? colors.onSurface : colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: onPressed,
          borderRadius: appRadius,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              spacing: 4,
              children: [
                Container(
                  width: _indicator.width,
                  height: _indicator.height,
                  decoration: BoxDecoration(
                    color: isSelected ? colors.secondaryContainer : null,
                    borderRadius: appRadius,
                  ),
                  child: Icon(
                    Icons.settings_outlined,
                    color: isSelected
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  context.l10n.navSettings,
                  style: theme.textTheme.labelMedium?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
