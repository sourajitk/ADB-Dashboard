import 'package:material_ui/material_ui.dart';

import '../../shared/l10n.dart';
import 'link_opener.dart';

/// Opens [url] in the browser, and says so if that fails.
Future<void> openLink(BuildContext context, LinkOpener links, Uri url) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.linkFailed;
  if (!await links.open(url) && messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
