import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/file_name.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/transfer_status.dart';
import 'apps_controller.dart';
import 'widgets/apk_progress.dart';
import 'widgets/app_details_panel.dart';
import 'widgets/app_filters.dart';
import 'widgets/app_table.dart';
import 'widgets/install_messages.dart';

class AppsScreen extends StatefulWidget {
  const AppsScreen({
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
  State<AppsScreen> createState() => _AppsScreenState();
}

class _AppsScreenState extends State<AppsScreen> {
  late final AppsController _apps;

  @override
  void initState() {
    super.initState();
    _apps = AppsController(
      widget.services.apps,
      widget.serial,
      catalog: widget.services.catalog,
      icons: widget.services.icons,
      installer: widget.services.installer,
      saver: widget.services.saver,
    );
    _apps.load().ignore();
  }

  @override
  void dispose() {
    _apps.dispose();
    super.dispose();
  }

  Future<void> _install() async {
    final path = await widget.services.dialogs.pickFile(extensions: ['apk']);
    if (path != null && mounted) {
      await reportInstall(context, fileName(path), _apps.install(path));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _apps,
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        PageHeader(
          picker: widget.picker,
          switcher: widget.switcher,
          subtitle: _summary(context),
          actions: [
            HeaderButton(
              child: FilledButton.icon(
                onPressed: _apps.isBusy ? null : _install,
                icon: const Icon(Icons.add),
                label: Text(context.l10n.installApk),
              ),
            ),
          ],
        ),
        AppFilters(apps: _apps),
        ?_buildStatus(),
        Expanded(child: _buildContent()),
      ],
    ),
  );

  /// What is running at the moment, in as much detail as is known.
  Widget? _buildStatus() {
    if (_apps.installing case final install?) {
      return Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ApkProgress(install: install),
        ),
      );
    }
    if (_apps.saving case final saving?) {
      return Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TransferStatus(transfer: saving),
        ),
      );
    }
    return _apps.isBusy || _apps.isLoading
        ? const LinearProgressIndicator()
        : null;
  }

  /// How many apps there are, once that is known.
  String _summary(BuildContext context) {
    if (_apps.isLoading || _apps.error != null) {
      return '';
    }
    final l10n = context.l10n;
    return _apps.showSystem
        ? l10n.systemAppCount(_apps.total)
        : l10n.userAppCount(_apps.total);
  }

  Widget _buildContent() {
    if (_apps.error case final error?) {
      return StateMessage(
        icon: Icons.error_outline,
        title: describeError(context.l10n, error),
        action: FilledButton(
          onPressed: _apps.load,
          child: Text(context.l10n.retry),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Expanded(child: AppTable(apps: _apps)),
          SizedBox(
            width: constraints.maxWidth < 1000 ? 288 : 320,
            child: AppDetailsPanel(
              apps: _apps,
              dialogs: widget.services.dialogs,
            ),
          ),
        ],
      ),
    );
  }
}
