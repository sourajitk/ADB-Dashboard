import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';

/// A link to try on the device, and the button that opens it.
class DeepLinkField extends StatefulWidget {
  const DeepLinkField({super.key, required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  State<DeepLinkField> createState() => _DeepLinkFieldState();
}

class _DeepLinkFieldState extends State<DeepLinkField> {
  final _link = TextEditingController();

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _open() {
    final link = _link.text.trim();
    if (link.isNotEmpty) {
      widget.onOpen(link);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Semantics(
        label: context.l10n.deepLink,
        child: TextField(
          controller: _link,
          style: monospace.copyWith(fontSize: 14),
          decoration: InputDecoration(
            hintText: context.l10n.deepLinkHint,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.controlHeight,
            ),
          ),
          onSubmitted: (_) => _open(),
        ),
      ),
      FilledButton.icon(
        onPressed: _open,
        icon: const Icon(Icons.open_in_new),
        label: Text(context.l10n.openOnDevice),
      ),
    ],
  );
}
