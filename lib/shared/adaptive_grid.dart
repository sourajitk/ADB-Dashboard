import 'package:material_ui/material_ui.dart';

import '../app/dimensions.dart';

/// Lays children out in as many equal columns as fit.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    super.key,
    required this.minItemWidth,
    required this.children,
    this.maxColumns = 2,
  });

  final double minItemWidth;
  final int maxColumns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppDimensions.pageGap;
      final fit = (constraints.maxWidth + gap) ~/ (minItemWidth + gap);
      final columns = fit.clamp(1, maxColumns);
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
