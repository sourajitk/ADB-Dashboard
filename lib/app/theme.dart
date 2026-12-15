import 'package:material_ui/material_ui.dart';

import 'control_themes.dart';
import 'palettes.dart';

/// Colors for device states that [ColorScheme] has no role for. They stay the
/// same in every scheme, so that a state never changes color with the theme.
final class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
  });

  static const StatusColors light = StatusColors(
    success: Color(0xFFC4EFCB),
    onSuccess: Color(0xFF00210B),
    warning: Color(0xFFFFDEA6),
    onWarning: Color(0xFF271900),
  );

  static const StatusColors dark = StatusColors(
    success: Color(0xFF0F5223),
    onSuccess: Color(0xFFC4EFCB),
    warning: Color(0xFF5D4200),
    onWarning: Color(0xFFFFDEA6),
  );

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;

  @override
  StatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
  }) => StatusColors(
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) => other == null
      ? this
      : StatusColors(
          success: Color.lerp(success, other.success, t)!,
          onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          onWarning: Color.lerp(onWarning, other.onWarning, t)!,
        );
}

/// Makes backgrounds pure black, which switches OLED pixels off. Raised
/// surfaces keep some of their tint, so that cards remain visible.
ColorScheme _blacken(ColorScheme colors) {
  Color dim(Color color) => Color.lerp(color, Colors.black, 0.45)!;
  return colors.copyWith(
    surface: Colors.black,
    surfaceDim: Colors.black,
    surfaceContainerLowest: Colors.black,
    surfaceContainerLow: dim(colors.surfaceContainerLow),
    surfaceContainer: dim(colors.surfaceContainer),
    surfaceContainerHigh: dim(colors.surfaceContainerHigh),
    surfaceContainerHighest: dim(colors.surfaceContainerHighest),
  );
}

/// [isOled] only affects the dark theme.
ThemeData buildTheme(
  Brightness brightness, {
  AppPalette palette = AppPalette.ocean,
  bool isOled = false,
}) {
  final isDark = brightness == Brightness.dark;
  final scheme = palette.scheme(brightness);
  return applyControlThemes(
    ThemeData(
      colorScheme: isDark && isOled ? _blacken(scheme) : scheme,
      // Desktop defaults to a compact density, which made controls differ in
      // height from one kind to the next.
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      extensions: [isDark ? StatusColors.dark : StatusColors.light],
    ),
  );
}
