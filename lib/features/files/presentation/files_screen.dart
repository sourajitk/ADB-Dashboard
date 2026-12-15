import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/dialogs.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/transfer_status.dart';
import '../domain/remote_entry.dart';
import 'files_controller.dart';
import 'widgets/file_drop_area.dart';
import 'widgets/file_path_bar.dart';
import 'widgets/file_shortcuts.dart';
import 'widgets/file_table.dart';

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
    _files = FilesController(
      widget.services.files,
      widget.serial,
      debuggableApps: () =>
          widget.services.catalog.debuggablePackages(widget.serial),
    );
    _files.open(FilesController.home).ignore();
  }

  @override
  void dispose() {
    _files.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    final paths = await widget.services.dialogs.pickFiles();
    if (mounted) {
      await _send(paths);
    }
  }

  Future<void> _send(List<String> paths) async {
    if (paths.isNotEmpty) {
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
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        _buildHeader(context),
        FilePathBar(files: _files),
        if (_files.isLoading) const LinearProgressIndicator(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              SizedBox(width: 200, child: FileShortcuts(files: _files)),
              Expanded(child: _buildFolder()),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildHeader(BuildContext context) {
    final l10n = context.l10n;
    final canAdd = !_files.isAppList;
    final isKnown = !_files.isLoading && _files.error == null;
    return PageHeader(
      switcher: widget.switcher,
      subtitle: isKnown ? l10n.itemCount(_files.entries.length) : '',
      actions: [
        HeaderButton(
          child: OutlinedButton.icon(
            onPressed: canAdd ? _newFolder : null,
            icon: const Icon(Icons.create_new_folder_outlined),
            label: Text(l10n.newFolder),
          ),
        ),
        HeaderButton(
          child: FilledButton.icon(
            onPressed: canAdd && _files.transfer == null ? _upload : null,
            icon: const Icon(Icons.upload),
            label: Text(l10n.upload),
          ),
        ),
      ],
    );
  }

  Widget _buildFolder() {
    final l10n = context.l10n;
    final transfer = _files.transfer;
    return FileDropArea(
      isEnabled: !_files.isAppList && transfer == null,
      onDrop: (paths) => _send(paths).ignore(),
      status: transfer == null
          ? null
          : Card.filled(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TransferStatus(transfer: transfer),
              ),
            ),
      child: switch (_files.error) {
        final error? => StateMessage(
          icon: Icons.error_outline,
          title: describeError(l10n, error),
          action: FilledButton(
            onPressed: _files.reload,
            child: Text(l10n.retry),
          ),
        ),
        null => FileTable(files: _files, dialogs: widget.services.dialogs),
      },
    );
  }
}
