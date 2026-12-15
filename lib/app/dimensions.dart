import 'package:material_ui/material_ui.dart';

/// Shared sizes, so that boxes match across pages.
abstract final class AppDimensions {
  /// Height of buttons, fields, pickers and segments.
  static const double controlHeight = 40;

  /// The one corner radius for buttons, fields, cards and dialogs. Half the
  /// control height, so that controls are fully rounded.
  static const double radius = controlHeight / 2;

  /// Minimum width of page header buttons, so that they match. A longer label
  /// widens its button instead of wrapping.
  static const double headerButtonWidth = 168;

  /// Width of the status and action boxes in lists and tables.
  static const double cellButtonWidth = 128;

  static const double searchWidth = 200;

  /// Width of the passing messages at the bottom, which would otherwise
  /// stretch across the whole window.
  static const double messageWidth = 360;

  /// Space between the header, filters and content of a page.
  static const double pageGap = 16;
}

const BorderRadius appRadius = BorderRadius.all(
  Radius.circular(AppDimensions.radius),
);

const RoundedRectangleBorder appShape = RoundedRectangleBorder(
  borderRadius: appRadius,
);
