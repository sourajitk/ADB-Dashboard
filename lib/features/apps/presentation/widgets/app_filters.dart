import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/search_field.dart';
import '../../../../shared/ticked_chip.dart';
import '../apps_controller.dart';

/// The chips that narrow the app list, and the search box.
class AppFilters extends StatelessWidget {
  const AppFilters({super.key, required this.apps});

  final AppsController apps;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Expanded(
        child: Wrap(spacing: 8, runSpacing: 8, children: _chips(context)),
      ),
      SizedBox(
        width: AppDimensions.searchWidth,
        child: SearchField(
          hint: context.l10n.searchApps,
          onChanged: apps.search,
        ),
      ),
    ],
  );

  List<Widget> _chips(BuildContext context) {
    final l10n = context.l10n;
    final filter = apps.filter;
    // A chosen filter stays switchable even if its data stops arriving.
    final canDebug = apps.canFilterDebuggable || filter.debuggableOnly;
    final canRun = apps.canFilterRunning || filter.runningOnly;
    return [
      TickedChip(
        label: l10n.userApps,
        isSelected: !apps.showSystem,
        onSelected: (_) => _show(system: false),
      ),
      TickedChip(
        label: l10n.systemApps,
        isSelected: apps.showSystem,
        onSelected: (_) => _show(system: true),
      ),
      TickedChip(
        label: l10n.debuggable,
        isSelected: filter.debuggableOnly,
        onSelected: canDebug
            ? (value) => apps.setDebuggableOnly(value: value)
            : null,
      ),
      TickedChip(
        label: l10n.running,
        isSelected: filter.runningOnly,
        onSelected: canRun
            ? (value) => apps.setRunningOnly(value: value)
            : null,
      ),
    ];
  }

  /// User and system apps are one choice of two, so neither switches off.
  void _show({required bool system}) {
    if (apps.showSystem != system) {
      apps.setShowSystem(value: system).ignore();
    }
  }
}
