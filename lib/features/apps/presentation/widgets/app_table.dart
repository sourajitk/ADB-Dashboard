import 'package:material_ui/material_ui.dart';

import '../../../../shared/file_dialogs.dart';
import '../../../../shared/l10n.dart';
import '../apps_controller.dart';
import 'app_row.dart';

/// The apps in a card under column headings. Only visible rows are built,
/// as there can be hundreds of system apps.
class AppTable extends StatelessWidget {
  const AppTable({super.key, required this.apps, required this.dialogs});

  final AppsController apps;
  final FileDialogs dialogs;

  @override
  Widget build(BuildContext context) {
    final visible = apps.apps;
    if (visible.isEmpty) {
      return Center(child: apps.isLoading ? null : Text(context.l10n.noApps));
    }
    // The card ends after its last row when the rows do not fill the page.
    return Align(
      alignment: Alignment.topCenter,
      child: Card.filled(
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppColumns.wide;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Headings(isWide: isWide),
                const Divider(height: 1),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) => AppRow(
                      key: ValueKey(visible[index].packageName),
                      app: visible[index],
                      apps: apps,
                      dialogs: dialogs,
                      isWide: isWide,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Headings extends StatelessWidget {
  const _Headings({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget heading(double width, String text) =>
        SizedBox(width: width, child: Text(text));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppColumns.inset,
        vertical: 12,
      ),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        child: Row(
          children: [
            Expanded(child: Text(l10n.columnApp)),
            if (isWide) ...[
              heading(AppColumns.version, l10n.columnVersion),
              heading(AppColumns.size, l10n.columnSize),
            ],
            // Starts above the first icon, which sits inside its button.
            SizedBox(
              width: AppColumns.actions,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(l10n.columnActions),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
