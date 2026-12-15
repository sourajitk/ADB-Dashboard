import 'package:material_ui/material_ui.dart';

/// The color schemes to choose from. Each seed is expanded into tonal
/// palettes the way Android's Monet (Material You) does it.
enum AppPalette {
  ocean(Color(0xFF0B57D0)),
  lavender(Color(0xFF6750A4)),
  rose(Color(0xFFB0276B)),
  coral(Color(0xFFB3401F)),
  amber(Color(0xFF9A6C00)),
  teal(Color(0xFF00796B));

  const AppPalette(this.seed);

  final Color seed;

  ColorScheme scheme(Brightness brightness) =>
      ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
}
