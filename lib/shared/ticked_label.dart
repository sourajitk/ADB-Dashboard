import 'package:material_ui/material_ui.dart';

/// The label of a choice that gains a tick when chosen. It keeps room for the
/// tick, so that nothing changes width on selection.
class TickedLabel extends StatelessWidget {
  const TickedLabel(this.text, {super.key, required this.isSelected});

  final String text;
  final bool isSelected;

  static const double _tickSize = 18;
  static const double _tickGap = 8;

  @override
  Widget build(BuildContext context) {
    // Without a tick, its room is split between both sides of the text.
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
