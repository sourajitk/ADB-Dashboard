import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../domain/file_clipboard.dart';
import '../files_controller.dart';
import 'file_commands.dart';

/// What was copied or cut, with a button to put it into the folder shown.
class FileClipboardBar extends StatelessWidget {
  const FileClipboardBar({
    super.key,
    required this.files,
    required this.clipboard,
  });

  final FilesController files;
  final FileClipboard clipboard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = clipboard.entries.length;
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          spacing: 8,
          children: [
            Icon(clipboard.isMove ? Icons.content_cut : Icons.copy, size: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clipboard.isMove
                        ? l10n.clipboardMove(count)
                        : l10n.clipboardCopy(count),
                  ),
                  if (!files.canPaste)
                    Text(
                      l10n.clipboardHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            TextButton(
              onPressed: files.clearClipboard,
              child: Text(l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: files.canPaste
                  ? () => pasteFiles(context, files)
                  : null,
              icon: const Icon(Icons.content_paste),
              label: Text(l10n.pasteHere),
            ),
          ],
        ),
      ),
    );
  }
}
