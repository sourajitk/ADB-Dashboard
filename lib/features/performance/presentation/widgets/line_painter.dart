import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Draws one series over a quiet grid. Missing values leave a gap.
class LinePainter extends CustomPainter {
  const LinePainter({
    required this.values,
    required this.capacity,
    required this.top,
    required this.line,
    required this.grid,
    required this.surface,
    this.hoveredAge,
  });

  final List<double?> values;
  final int capacity;
  final double top;
  final int? hoveredAge;
  final Color line;
  final Color grid;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final fraction in const [0.0, 0.5, 1.0]) {
      final y = size.height * fraction;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    _drawSeries(canvas, size);
    _drawHover(canvas, size, gridPaint);
  }

  Offset _point(Size size, int age, double value) => Offset(
    size.width - age * size.width / (capacity - 1),
    size.height * (1 - value / top),
  );

  void _drawSeries(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path();
    var isDrawing = false;
    for (var index = 0; index < values.length; index++) {
      final value = values[index];
      if (value == null) {
        isDrawing = false;
        continue;
      }
      final point = _point(size, values.length - 1 - index, value);
      if (isDrawing) {
        path.lineTo(point.dx, point.dy);
      } else {
        path.moveTo(point.dx, point.dy);
      }
      isDrawing = true;
    }
    canvas.drawPath(path, stroke);
  }

  void _drawHover(Canvas canvas, Size size, Paint gridPaint) {
    final age = hoveredAge;
    if (age == null) {
      return;
    }
    final x = _point(size, age, 0).dx;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    final index = values.length - 1 - age;
    final value = index < 0 ? null : values[index];
    if (value != null) {
      final point = _point(size, age, value);
      canvas
        ..drawCircle(point, 6, Paint()..color = surface)
        ..drawCircle(point, 4, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(LinePainter old) =>
      !listEquals(old.values, values) ||
      old.hoveredAge != hoveredAge ||
      old.top != top ||
      old.line != line ||
      old.grid != grid;
}
