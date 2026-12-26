import 'package:material_ui/material_ui.dart';

import '../app/dimensions.dart';

/// Title and actions that wrap on narrow windows. A page with several
/// sections shows [switcher] where the title would be, and one about a single
/// device the [picker] for it.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.title,
    this.switcher,
    this.picker,
    this.subtitle,
    this.actions = const [],
  }) : assert((title == null) != (switcher == null), 'Pass exactly one');

  final String? title;
  final Widget? switcher;
  final Widget? picker;

  /// A few words after the title or switcher.
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildLead(context),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        ),
      ],
    ),
  );

  Widget _buildLead(BuildContext context) {
    final theme = Theme.of(context);
    final title = this.title;
    final subtitle = this.subtitle;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (title != null) Text(title, style: theme.textTheme.headlineMedium),
        ?picker,
        ?switcher,
        if (subtitle != null)
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Gives a header button the shared width.
class HeaderButton extends StatelessWidget {
  const HeaderButton({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.headerButtonWidth,
    ),
    child: child,
  );
}

/// A centred explanation for empty and failed states, or for waiting.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required IconData this.icon,
    required this.title,
    this.body,
    this.action,
  }) : isBusy = false;

  /// Shows an endless spinner instead of an icon.
  const StateMessage.busy({super.key, required this.title, this.body})
    : icon = null,
      action = null,
      isBusy = true;

  final IconData? icon;
  final bool isBusy;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = this.icon;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              if (icon != null)
                Icon(icon, size: 48, color: theme.colorScheme.primary)
              else
                const SizedBox.square(
                  dimension: 48,
                  child: CircularProgressIndicator(),
                ),
              Text(
                title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (body case final body?)
                Text(body, textAlign: TextAlign.center),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
