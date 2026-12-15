import 'package:material_ui/material_ui.dart';

import 'dimensions.dart';

const Size _minimumButton = Size(96, AppDimensions.controlHeight);

const BoxConstraints _fieldIcon = BoxConstraints(
  minWidth: AppDimensions.controlHeight,
  minHeight: AppDimensions.controlHeight,
);

const ButtonStyle _button = ButtonStyle(
  minimumSize: WidgetStatePropertyAll(_minimumButton),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
  shape: WidgetStatePropertyAll(appShape),
);

const InputDecorationThemeData _field = InputDecorationThemeData(
  isDense: true,
  border: OutlineInputBorder(borderRadius: appRadius),
  // Wide enough for floating labels to clear the rounded corner.
  contentPadding: EdgeInsets.symmetric(
    horizontal: AppDimensions.radius,
    vertical: 8,
  ),
  prefixIconConstraints: _fieldIcon,
  suffixIconConstraints: _fieldIcon,
);

const MenuStyle _menu = MenuStyle(shape: WidgetStatePropertyAll(appShape));

/// Keeps tooltips from ever popping up. They stay in place because they name
/// icon buttons for screen readers, which `TooltipVisibility` would undo, and
/// the theme has no off switch: hovering is made to wait far too long instead.
const TooltipThemeData _noPopups = TooltipThemeData(
  waitDuration: Duration(days: 1),
  triggerMode: TooltipTriggerMode.manual,
  showOnFocus: false,
);

/// Gives every component the same corner radius and control height.
ThemeData applyControlThemes(ThemeData theme) =>
    _applySurfaces(_applyControls(theme));

ThemeData _applyControls(ThemeData theme) => theme.copyWith(
  filledButtonTheme: const FilledButtonThemeData(style: _button),
  outlinedButtonTheme: const OutlinedButtonThemeData(style: _button),
  textButtonTheme: const TextButtonThemeData(style: _button),
  segmentedButtonTheme: const SegmentedButtonThemeData(style: _button),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AppDimensions.controlHeight),
      shape: appShape,
    ),
  ),
  inputDecorationTheme: _field,
  dropdownMenuTheme: DropdownMenuThemeData(
    menuStyle: _menu,
    inputDecorationTheme: _field.copyWith(
      constraints: const BoxConstraints.tightFor(
        height: AppDimensions.controlHeight,
      ),
    ),
  ),
);

ThemeData _applySurfaces(ThemeData theme) => theme.copyWith(
  // No outer margin, so that cards line up with the controls around them.
  // The default fill, surfaceContainerHighest, looked heavy on the page.
  cardTheme: CardThemeData(
    shape: appShape,
    margin: EdgeInsets.zero,
    color: theme.colorScheme.surfaceContainer,
  ),
  dialogTheme: const DialogThemeData(shape: appShape),
  listTileTheme: const ListTileThemeData(shape: appShape),
  menuTheme: const MenuThemeData(style: _menu),
  navigationRailTheme: const NavigationRailThemeData(indicatorShape: appShape),
  snackBarTheme: const SnackBarThemeData(
    shape: appShape,
    behavior: SnackBarBehavior.floating,
    width: AppDimensions.messageWidth,
  ),
  tooltipTheme: _noPopups,
);
