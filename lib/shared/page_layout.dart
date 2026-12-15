import 'package:material_ui/material_ui.dart';

import '../app/dimensions.dart';

/// Title and actions that wrap on narrow windows. A page with several
/// sections shows [switcher] where the title would be.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    this.title,
    this.switcher,
    this.actions = const [],
  }) : assert((title == null) != (switcher == null), 'Pass exactly one');

  final String? title;
  final Widget? switcher;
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
        if (title case final title?)
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ?switcher,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        ),
      ],
    ),
  );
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

/// A centred explanation for empty and failed states.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Icon(icon, size: 48, color: theme.colorScheme.primary),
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
