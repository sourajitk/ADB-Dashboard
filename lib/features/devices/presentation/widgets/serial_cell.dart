import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';

/// A serial number with a right-click menu for copying it. A click or Enter
/// opens the same menu, for people not using a right mouse button.
class SerialCell extends StatelessWidget {
  const SerialCell(this.serial, {super.key, required this.maxWidth});

  final String serial;
  final double maxWidth;

  /// Room between the text and the edge of its hover highlight. The column
  /// heading is inset by the same amount so that the two stay aligned.
  static const EdgeInsets inset = EdgeInsets.symmetric(horizontal: 12);

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.serialCopied;
    await Clipboard.setData(ClipboardData(text: serial));
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        leadingIcon: const Icon(Icons.copy),
        onPressed: () => _copy(context),
        child: Text(context.l10n.copySerial),
      ),
    ],
    builder: (context, menu, _) => InkWell(
      borderRadius: appRadius,
      onTap: menu.open,
      onSecondaryTapDown: (details) =>
          menu.open(position: details.localPosition),
      child: Padding(
        padding: inset + const EdgeInsets.symmetric(vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Text(serial, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    ),
  );
}
