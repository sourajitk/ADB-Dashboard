import 'package:material_ui/material_ui.dart';

/// A single-choice segmented button that ticks the chosen segment. Every
/// segment keeps room for the tick, so nothing changes width on selection.
class TickedSegmentedButton<T> extends StatelessWidget {
  const TickedSegmentedButton({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// The label of each choice, in the order shown.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  static const double _tickSize = 18;
  static const double _tickGap = 8;

  @override
  Widget build(BuildContext context) => SegmentedButton<T>(
    // The built-in tick takes no room until it appears.
    showSelectedIcon: false,
    segments: [
      for (final MapEntry(:key, :value) in options.entries)
        ButtonSegment(value: key, label: _label(value, key == selected)),
    ],
    selected: {selected},
    onSelectionChanged: (selection) => onSelected(selection.single),
  );

  /// Without a tick, its room is split between both sides of the text.
  Widget _label(String text, bool isSelected) {
    const spare = SizedBox(width: (_tickSize + _tickGap) / 2);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isSelected) ...const [
          Icon(Icons.check, size: _tickSize),
          SizedBox(width: _tickGap),
        ] else
          spare,
        // Wraps rather than overflows when space or large text demands it.
        Flexible(child: Text(text)),
        if (!isSelected) spare,
      ],
    );
  }
}
