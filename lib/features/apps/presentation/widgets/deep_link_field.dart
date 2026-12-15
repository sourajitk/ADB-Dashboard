import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';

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
  Widget build(BuildContext context) => TextField(
    controller: _link,
    decoration: InputDecoration(
      labelText: context.l10n.deepLink,
      hintText: context.l10n.deepLinkHint,
      suffixIcon: IconButton(
        tooltip: context.l10n.openOnDevice,
        icon: const Icon(Icons.open_in_new),
        onPressed: _open,
      ),
    ),
    onSubmitted: (_) => _open(),
  );
}
