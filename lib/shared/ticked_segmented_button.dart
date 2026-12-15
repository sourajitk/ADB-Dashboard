import 'package:material_ui/material_ui.dart';

import 'ticked_label.dart';

/// A single-choice segmented button that ticks the chosen segment.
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

  @override
  Widget build(BuildContext context) => SegmentedButton<T>(
    // The built-in tick takes no room until it appears.
    showSelectedIcon: false,
    segments: [
      for (final MapEntry(:key, :value) in options.entries)
        ButtonSegment(
          value: key,
          label: TickedLabel(value, isSelected: key == selected),
        ),
    ],
    selected: {selected},
    onSelectionChanged: (selection) => onSelected(selection.single),
  );
}
