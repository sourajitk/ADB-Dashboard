import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';

/// Takes files dragged in from the computer, anywhere over [child], and says
/// so while they are held over it.
class FileDropArea extends StatefulWidget {
  const FileDropArea({
    super.key,
    required this.isEnabled,
    required this.onDrop,
    required this.child,
  });

  final bool isEnabled;
  final ValueChanged<List<String>> onDrop;
  final Widget child;

  @override
  State<FileDropArea> createState() => _FileDropAreaState();
}

class _FileDropAreaState extends State<FileDropArea> {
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
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_isOver && widget.isEnabled) const _DropHint(),
      ],
    ),
  );
}

class _DropHint extends StatelessWidget {
  const _DropHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CustomPaint(
      foregroundPainter: _DashedBorder(colors.primary),
      child: Material(
        color: colors.primaryContainer.withValues(alpha: 0.92),
        borderRadius: appRadius,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            Icon(Icons.upload, size: 48, color: colors.onPrimaryContainer),
            Text(
              context.l10n.dropHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
          ],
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
