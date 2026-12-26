import 'package:material_ui/material_ui.dart';

import '../../../../shared/byte_size.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../domain/remote_entry.dart';
import '../files_controller.dart';
import 'file_format.dart';

/// Shows all that is known about one file or folder.
Future<void> showFileDetails(
  BuildContext context,
  FilesController files,
  RemoteEntry entry,
) => showDialog<void>(
  context: context,
  builder: (context) => _FileDetailsDialog(
    entry: entry,
    path: joinRemote(files.path, entry.name),
    // Read once, as adding up a large folder takes a while.
    size: files.sizeOf(entry),
  ),
);

class _FileDetailsDialog extends StatelessWidget {
  const _FileDetailsDialog({
    required this.entry,
    required this.path,
    required this.size,
  });

  final RemoteEntry entry;
  final String path;
  final Future<int?> size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      icon: Icon(iconFor(entry)),
      title: Text(entry.name),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              _Detail(l10n.detailPath, path),
              FutureBuilder(
                future: size,
                builder: (context, snapshot) => _Detail(
                  l10n.columnSize,
                  snapshot.connectionState != ConnectionState.done
                      ? l10n.detailCalculating
                      : switch (snapshot.data) {
                          final bytes? => formatBytes(l10n, bytes),
                          null => l10n.notAvailable,
                        },
                ),
              ),
              _Detail(l10n.columnModified, describeModified(context, entry)),
              _Detail(l10n.permissions, entry.permissions),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SelectableText(value, style: monospace),
      ],
    );
  }
}
