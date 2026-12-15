import 'package:material_ui/material_ui.dart';

import '../app/dimensions.dart';
import 'ticked_label.dart';

/// A filter chip of the shared control height that ticks when chosen.
class TickedChip extends StatelessWidget {
  const TickedChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;

  /// Null disables the chip.
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    showCheckmark: false,
    label: TickedLabel(label, isSelected: isSelected),
    selected: isSelected,
    onSelected: onSelected,
    shape: appShape,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    // The chip is 32 px plus its 1 px outline on each side; this adds the
    // rest of the control height.
    labelPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
  );
}
