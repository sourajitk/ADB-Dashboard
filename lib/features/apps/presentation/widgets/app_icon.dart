import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';

/// An app's launcher icon, or a generic one until it has loaded.
class AppIcon extends StatelessWidget {
  const AppIcon(this.bytes, {super.key});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.android, color: colors.onPrimaryContainer),
    );
    final bytes = this.bytes;
    // A fixed box, so that rows do not shift when the icon arrives.
    return SizedBox.square(
      dimension: AppDimensions.controlHeight,
      child: bytes == null
          ? fallback
          : Image.memory(
              bytes,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}
