import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/transfer_status.dart';
import 'file_listing.dart';
import 'files_controller.dart';
import 'widgets/file_clipboard_bar.dart';
import 'widgets/file_commands.dart';
import 'widgets/file_drop_area.dart';
import 'widgets/file_path_bar.dart';
import 'widgets/file_shortcut_keys.dart';
import 'widgets/file_shortcuts.dart';
import 'widgets/file_table.dart';

class FilesScreen extends StatefulWidget {
  const FilesScreen({
    super.key,
    required this.serial,
    required this.services,
    required this.picker,
    required this.switcher,
  });

  final String serial;
  final AppServices services;
  final Widget picker;
  final Widget switcher;

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  late final FilesController _files;
  late final FileListing _listing;

  @override
  void initState() {
    super.initState();
    _files = FilesController(
      widget.services.files,
      widget.serial,
      arranger: widget.services.arranger,
      debuggableApps: () =>
          widget.services.catalog.debuggablePackages(widget.serial),
    );
    _listing = FileListing(_files);
    _files.reload().ignore();
  }

  @override
  void dispose() {
    _listing.dispose();
    _files.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    final paths = await widget.services.dialogs.pickFiles();
    if (mounted) {
      await uploadFiles(context, _files, paths);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_files, _listing]),
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        _buildHeader(context),
        FilePathBar(files: _files, listing: _listing),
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
        ?_buildStatus(),
      ],
    ),
  );

  Widget _buildHeader(BuildContext context) {
    final l10n = context.l10n;
    final canAdd = !_files.isAppList && !_files.isBusy;
    final isKnown = !_files.isLoading && _files.error == null;
    return PageHeader(
      picker: widget.picker,
      switcher: widget.switcher,
      subtitle: isKnown ? l10n.itemCount(_listing.visible.length) : '',
      actions: [
        HeaderButton(
          child: OutlinedButton.icon(
            onPressed: canAdd ? () => createFolder(context, _files) : null,
            icon: const Icon(Icons.create_new_folder_outlined),
            label: Text(l10n.newFolder),
          ),
        ),
        HeaderButton(
          child: FilledButton.icon(
            onPressed: canAdd ? _upload : null,
            icon: const Icon(Icons.upload),
            label: Text(l10n.upload),
          ),
        ),
      ],
    );
  }

  Widget _buildFolder() {
    final l10n = context.l10n;
    final content = switch (_files.error) {
      final error? => StateMessage(
        icon: Icons.error_outline,
        title: describeError(l10n, error),
        action: FilledButton(onPressed: _files.reload, child: Text(l10n.retry)),
      ),
      null => FileTable(
        files: _files,
        listing: _listing,
        dialogs: widget.services.dialogs,
      ),
    };
    return FileShortcutKeys(
      files: _files,
      listing: _listing,
      child: FileDropArea(
        isEnabled: !_files.isAppList && !_files.isBusy,
        onDrop: (paths) => uploadFiles(context, _files, paths).ignore(),
        // Over the content, so that it does not jump while loading.
        child: Stack(
          fit: StackFit.expand,
          children: [
            content,
            if (_files.isLoading || (_files.isBusy && _files.transfer == null))
              const Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }

  /// The copy that is running, or else what waits to be pasted.
  Widget? _buildStatus() {
    if (_files.transfer case final transfer?) {
      return Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TransferStatus(transfer: transfer),
        ),
      );
    }
    return switch (_files.clipboard) {
      final clipboard? => FileClipboardBar(files: _files, clipboard: clipboard),
      null => null,
    };
  }
}
