import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/dialogs.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/transfer_status.dart';
import '../domain/remote_entry.dart';
import 'file_tile.dart';
import 'files_controller.dart';

class FilesScreen extends StatefulWidget {
  const FilesScreen({
    super.key,
    required this.serial,
    required this.services,
    required this.switcher,
  });

  final String serial;
  final AppServices services;
  final Widget switcher;

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  late final FilesController _files;

  @override
  void initState() {
    super.initState();
    _files = FilesController(widget.services.files, widget.serial);
    _files.open(FilesController.home).ignore();
  }

  @override
  void dispose() {
    _files.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    final paths = await widget.services.dialogs.pickFiles();
    if (paths.isNotEmpty && mounted) {
      await report(
        context,
        _files.push(paths),
        success: context.l10n.actionDone,
      );
    }
  }

  Future<void> _newFolder() async {
    final l10n = context.l10n;
    final name = await promptText(
      context,
      title: l10n.newFolder,
      label: l10n.folderName,
      action: l10n.create,
      validate: (value) => isValidRemoteName(value) ? null : l10n.nameInvalid,
    );
    if (name != null && mounted) {
      await report(context, _files.createFolder(name));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _files,
    builder: (context, _) {
      final l10n = context.l10n;
      final isCopying = _files.transfer != null;
      return Column(
        spacing: AppDimensions.pageGap,
        children: [
          PageHeader(
            switcher: widget.switcher,
            actions: [
              HeaderButton(
                child: OutlinedButton.icon(
                  onPressed: _newFolder,
                  icon: const Icon(Icons.create_new_folder_outlined),
                  label: Text(l10n.newFolder),
                ),
              ),
              HeaderButton(
                child: FilledButton.icon(
                  onPressed: isCopying ? null : _upload,
                  icon: const Icon(Icons.upload),
                  label: Text(l10n.upload),
                ),
              ),
            ],
          ),
          _PathBar(files: _files),
          if (_files.isLoading) const LinearProgressIndicator(),
          Expanded(child: _buildEntries()),
          if (_files.transfer case final transfer?)
            Card.filled(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TransferStatus(transfer: transfer),
              ),
            ),
        ],
      );
    },
  );

  Widget _buildEntries() {
    final l10n = context.l10n;
    if (_files.error case final error?) {
      return StateMessage(
        icon: Icons.error_outline,
        title: describeError(l10n, error),
        action: FilledButton(onPressed: _files.reload, child: Text(l10n.retry)),
      );
    }
    final entries = _files.entries;
    if (entries.isEmpty && !_files.isLoading) {
      return Center(child: Text(l10n.emptyFolder));
    }
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) => FileTile(
        key: ValueKey(entries[index].name),
        entry: entries[index],
        files: _files,
        dialogs: widget.services.dialogs,
      ),
    );
  }
}

class _PathBar extends StatelessWidget {
  const _PathBar({required this.files});

  final FilesController files;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: context.l10n.upFolder,
        icon: const Icon(Icons.arrow_upward),
        onPressed: files.path == '/' ? null : files.up,
      ),
      Expanded(child: SelectableText(files.path, maxLines: 1)),
      IconButton(
        tooltip: context.l10n.refresh,
        icon: const Icon(Icons.refresh),
        onPressed: files.reload,
      ),
    ],
  );
}
