import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import 'line_painter.dart';

/// A single measure over time. The newest value is at the right edge.
/// Hovering shows the value at that time.
class MetricChart extends StatefulWidget {
  const MetricChart({
    super.key,
    required this.title,
    required this.values,
    required this.capacity,
    required this.interval,
    required this.minTop,
    required this.format,
  });

  final String title;
  final List<double?> values;
  final int capacity;
  final Duration interval;

  /// The top of the scale is at least this.
  final double minTop;
  final String Function(double value) format;

  @override
  State<MetricChart> createState() => _MetricChartState();
}

class _MetricChartState extends State<MetricChart> {
  /// The hovered position, counted back from the newest sample.
  int? _age;

  void _hover(double x, double width) {
    final step = width / (widget.capacity - 1);
    final age = ((width - x) / step).round().clamp(0, widget.capacity - 1);
    if (age != _age) {
      setState(() => _age = age);
    }
  }

  double? _valueAt(int age) {
    final index = widget.values.length - 1 - age;
    return index < 0 ? null : widget.values[index];
  }

  double get _top {
    final highest = widget.values.nonNulls.fold(widget.minTop, math.max);
    // Rounds up to a readable step.
    final step = highest > 500 ? 250 : 20;
    return (highest / step).ceil() * step.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final age = _age;
    final value = _valueAt(age ?? 0);
    final reading = value == null ? l10n.noData : widget.format(value);
    return SectionCard(
      title: widget.title,
      trailing: Text(
        age == null
            ? reading
            : '$reading · '
                  '${l10n.secondsAgo(age * widget.interval.inSeconds)}',
        style: text.titleMedium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(widget.format(_top), style: text.labelSmall),
          Semantics(
            label: '${widget.title}: $reading',
            child: _buildPlot(context),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.secondsAgo(
                  (widget.capacity - 1) * widget.interval.inSeconds,
                ),
                style: text.labelSmall,
              ),
              Text(l10n.now, style: text.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlot(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => MouseRegion(
        onHover: (event) =>
            _hover(event.localPosition.dx, constraints.maxWidth),
        onExit: (_) => setState(() => _age = null),
        child: CustomPaint(
          size: Size(constraints.maxWidth, 120),
          painter: LinePainter(
            values: widget.values,
            capacity: widget.capacity,
            top: _top,
            hoveredAge: _age,
            // A test checks its contrast with the card in every scheme.
            line: colors.primary,
            grid: colors.outlineVariant,
            surface: colors.surfaceContainerHighest,
          ),
        ),
      ),
    );
  }
}
