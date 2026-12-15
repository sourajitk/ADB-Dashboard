import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../../../app/dimensions.dart';
import '../../../shared/l10n.dart';

/// The QR code the phone scans, with the steps to get there.
class QrPane extends StatelessWidget {
  const QrPane({super.key, required this.payload});

  final String payload;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [l10n.qrStep1, l10n.qrStep2, l10n.qrStep3, l10n.qrStep4];
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      children: [
        Semantics(
          label: l10n.qrSemantics,
          image: true,
          // Scanners need dark on light in both themes.
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: appRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CustomPaint(
                size: const Size.square(200),
                painter: _QrPainter(payload),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 320,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final (index, step) in steps.indexed)
                Row(
                  spacing: 12,
                  children: [
                    _StepNumber(index + 1),
                    Expanded(child: Text(step)),
                  ],
                ),
              Text(l10n.qrWaiting),
              const LinearProgressIndicator(),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepNumber extends StatelessWidget {
  const _StepNumber(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: AppDimensions.controlHeight,
      height: AppDimensions.controlHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: appRadius,
      ),
      child: Text(
        '$number',
        style: TextStyle(color: colors.onPrimaryContainer),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.payload);

  final String payload;

  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(payload)));
    final cell = size.width / image.moduleCount;
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var column = 0; column < image.moduleCount; column++) {
        if (image.isDark(row, column)) {
          // The small overlap hides seams between neighbouring cells.
          canvas.drawRect(
            Rect.fromLTWH(column * cell, row * cell, cell + 0.3, cell + 0.3),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate.payload != payload;
}
