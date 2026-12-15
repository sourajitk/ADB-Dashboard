import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/search_field.dart';
import '../../../shared/ticked_segmented_button.dart';
import 'apps_controller.dart';
import 'widgets/app_details_panel.dart';
import 'widgets/app_list.dart';

class AppsScreen extends StatefulWidget {
  const AppsScreen({
    super.key,
    required this.serial,
    required this.services,
    required this.switcher,
  });

  final String serial;
  final AppServices services;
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
      icons: widget.services.icons,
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
      await report(
        context,
        _apps.install(path),
        success: context.l10n.actionDone,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _apps,
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        PageHeader(
          switcher: widget.switcher,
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
        _Filters(apps: _apps),
        if (_apps.isBusy || _apps.isLoading) const LinearProgressIndicator(),
        Expanded(child: _buildContent()),
      ],
    ),
  );

  Widget _buildContent() {
    final list = AppList(apps: _apps);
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(flex: 3, child: list),
        Expanded(
          flex: 2,
          child: AppDetailsPanel(apps: _apps, dialogs: widget.services.dialogs),
        ),
      ],
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.apps});

  final AppsController apps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      spacing: 12,
      children: [
        TickedSegmentedButton<bool>(
          options: {false: l10n.userApps, true: l10n.systemApps},
          selected: apps.showSystem,
          onSelected: (showSystem) => apps.setShowSystem(value: showSystem),
        ),
        Expanded(
          child: SearchField(hint: l10n.searchApps, onChanged: apps.search),
        ),
      ],
    );
  }
}
