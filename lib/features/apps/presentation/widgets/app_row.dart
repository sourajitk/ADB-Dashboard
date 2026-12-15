import 'package:material_ui/material_ui.dart';

import '../../../../shared/byte_size.dart';
import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../domain/app_info.dart';
import '../apps_controller.dart';
import 'app_commands.dart';
import 'app_icon.dart';

/// Column sizes shared by the rows and the headings of the app table.
abstract final class AppColumns {
  static const double version = 96;
  static const double size = 80;

  /// Four icon buttons.
  static const double actions = 160;
  static const double inset = 16;

  /// Narrower tables put the version and size under the name.
  static const double wide = 600;
}

/// One app, with the actions that need no further input.
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.app,
    required this.apps,
    required this.dialogs,
    required this.isWide,
  });

  final AppInfo app;
  final AppsController apps;
  final FileDialogs dialogs;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final isSelected = apps.selected?.packageName == app.packageName;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: isSelected,
      child: Material(
        color: isSelected ? colors.secondaryContainer : Colors.transparent,
        child: InkWell(
          onTap: () => report(context, apps.select(app.packageName)),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppColumns.inset,
              vertical: 12,
            ),
            child: Row(children: _cells(context)),
          ),
        ),
      ),
    );
  }

  List<Widget> _cells(BuildContext context) {
    final l10n = context.l10n;
    final version = app.version ?? l10n.notAvailable;
    final size = switch (app.sizeBytes) {
      final bytes? => formatBytes(l10n, bytes),
      null => l10n.notAvailable,
    };
    return [
      AppIcon(apps.icon(app.packageName)),
      const SizedBox(width: 12),
      Expanded(child: _name(context, isWide ? null : '$version · $size')),
      if (isWide) ...[
        _cell(AppColumns.version, version),
        _cell(AppColumns.size, size),
      ],
      SizedBox(width: AppColumns.actions, child: _actions(context)),
    ];
  }

  Widget _name(BuildContext context, String? extra) {
    final theme = Theme.of(context);
    Text line(String text, TextStyle? style) =>
        Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line(app.name, theme.textTheme.titleSmall),
        line(app.packageName, monospace),
        if (extra != null) line(extra, theme.textTheme.bodySmall),
      ],
    );
  }

  Widget _cell(double width, String text) => SizedBox(
    width: width,
    child: Text(
      text,
      style: monospace,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
  );

  Widget _actions(BuildContext context) {
    final l10n = context.l10n;
    final package = app.packageName;
    Widget action(String label, IconData icon, VoidCallback onPressed) =>
        IconButton(
          tooltip: label,
          icon: Icon(icon),
          onPressed: apps.isBusy ? null : onPressed,
        );
    return Row(
      children: [
        action(l10n.launch, Icons.play_arrow, () {
          report(context, apps.launch(package)).ignore();
        }),
        action(l10n.forceStop, Icons.stop, () {
          report(context, apps.forceStop(package)).ignore();
        }),
        action(l10n.saveApk, Icons.download, () {
          saveApk(context, apps, package, dialogs).ignore();
        }),
        action(l10n.uninstall, Icons.delete_outline, () {
          confirmUninstall(context, apps, package).ignore();
        }),
      ],
    );
  }
}
