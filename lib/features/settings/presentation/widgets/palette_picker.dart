import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../app/palettes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n.dart';

/// One round swatch per color scheme, as in Android's wallpaper colors.
class PalettePicker extends StatelessWidget {
  const PalettePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AppPalette selected;
  final ValueChanged<AppPalette> onSelected;

  String _name(AppLocalizations l10n, AppPalette palette) => switch (palette) {
    AppPalette.ocean => l10n.paletteOcean,
    AppPalette.lavender => l10n.paletteLavender,
    AppPalette.rose => l10n.paletteRose,
    AppPalette.coral => l10n.paletteCoral,
    AppPalette.amber => l10n.paletteAmber,
    AppPalette.teal => l10n.paletteTeal,
  };

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final palette in AppPalette.values)
        _Swatch(
          palette: palette,
          name: _name(context.l10n, palette),
          isSelected: palette == selected,
          onTap: () => onSelected(palette),
        ),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.palette,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final AppPalette palette;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        borderRadius: appRadius,
        onTap: onTap,
        child: SizedBox(
          width: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              spacing: 8,
              children: [_buildCircle(context), Text(name)],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildCircle(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final colors = palette.scheme(theme.brightness);
    return SizedBox.square(
      dimension: 48,
      child: CustomPaint(
        painter: _SwatchPainter(
          colors.primary,
          colors.secondaryContainer,
          colors.tertiary,
        ),
        // A tick as well, so the choice does not rest on color alone.
        child: isSelected
            ? Center(
                child: CircleAvatar(
                  radius: 12,
                  backgroundColor: theme.surface,
                  child: Icon(Icons.check, size: 16, color: theme.onSurface),
                ),
              )
            : null,
      ),
    );
  }
}

/// The top half is the main color, the quarters below are its companions.
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.primary, this.secondary, this.tertiary);

  final Color primary;
  final Color secondary;
  final Color tertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    void slice(double start, double sweep, Color color) =>
        canvas.drawArc(bounds, start, sweep, true, Paint()..color = color);
    slice(math.pi, math.pi, primary);
    slice(math.pi / 2, math.pi / 2, secondary);
    slice(0, math.pi / 2, tertiary);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.primary != primary ||
      old.secondary != secondary ||
      old.tertiary != tertiary;
}
