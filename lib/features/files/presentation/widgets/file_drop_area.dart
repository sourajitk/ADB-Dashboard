import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';

/// Takes files dragged in from the computer, anywhere over [child]. The
/// dashed hint is left out when there is no room, until something is dragged.
class FileDropArea extends StatefulWidget {
  const FileDropArea({
    super.key,
    required this.isEnabled,
    required this.onDrop,
    required this.child,
    this.status,
  });

  final bool isEnabled;
  final ValueChanged<List<String>> onDrop;
  final Widget child;

  /// Shown between the child and the hint.
  final Widget? status;

  @override
  State<FileDropArea> createState() => _FileDropAreaState();
}

class _FileDropAreaState extends State<FileDropArea> {
  static const double _roomForHint = 400;

  bool _isOver = false;

  void _hover({required bool isOver}) => setState(() => _isOver = isOver);

  @override
  Widget build(BuildContext context) => DropTarget(
    enable: widget.isEnabled,
    onDragEntered: (_) => _hover(isOver: true),
    onDragExited: (_) => _hover(isOver: false),
    onDragDone: (details) {
      _hover(isOver: false);
      widget.onDrop([for (final file in details.files) file.path]);
    },
    child: LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(child: widget.child),
          ?widget.status,
          if (widget.isEnabled &&
              (_isOver || constraints.maxHeight >= _roomForHint))
            _DropHint(isOver: _isOver),
        ],
      ),
    ),
  );
}

class _DropHint extends StatelessWidget {
  const _DropHint({required this.isOver});

  final bool isOver;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DashedBorder(isOver ? colors.primary : colors.outline),
      child: Material(
        color: isOver ? colors.primaryContainer : Colors.transparent,
        borderRadius: appRadius,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(context.l10n.dropHint, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  static const double _dash = 6;
  static const double _gap = 4;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()..addRRect(appRadius.toRRect(Offset.zero & size));
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
