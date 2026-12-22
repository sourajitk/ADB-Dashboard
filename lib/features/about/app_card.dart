import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/l10n.dart';
import '../../shared/section_card.dart';
import 'about_info.dart';
import 'app_updates.dart';
import 'link_opener.dart';
import 'open_link.dart';

/// The app's version, whether there is a newer one, its source and licenses.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.links, required this.updates});

  final LinkOpener links;
  final AppUpdates updates;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: updates,
    builder: (context, _) {
      final l10n = context.l10n;
      return SectionCard(
        title: l10n.appTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(l10n.appVersion(AboutInfo.version)),
            ?_buildStatus(context),
            Text(l10n.appDescription),
            _buildButtons(context),
          ],
        ),
      );
    },
  );

  Widget? _buildStatus(BuildContext context) {
    final status = _describe(context.l10n);
    if (status == null) {
      return null;
    }
    final hasFailed = updates.status == AppUpdateStatus.failed;
    return Semantics(
      liveRegion: true,
      child: Text(
        status,
        style: hasFailed
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
    );
  }

  String? _describe(AppLocalizations l10n) => switch (updates.status) {
    AppUpdateStatus.unknown => null,
    AppUpdateStatus.checking => l10n.toolChecking,
    AppUpdateStatus.upToDate => l10n.appUpToDate,
    AppUpdateStatus.available => l10n.toolUpdateAvailable(
      updates.newVersion ?? '',
    ),
    AppUpdateStatus.failed => l10n.appUpdateFailed,
  };

  Widget _buildButtons(BuildContext context) {
    final l10n = context.l10n;
    final newVersion = updates.newVersion;
    final isChecking = updates.status == AppUpdateStatus.checking;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (newVersion != null)
          FilledButton.icon(
            onPressed: () =>
                openLink(context, links, AppUpdates.pageOf(newVersion)),
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.appUpdateGet),
          )
        else
          FilledButton.tonalIcon(
            onPressed: isChecking ? null : updates.check,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.appUpdateCheck),
          ),
        OutlinedButton.icon(
          onPressed: () => openLink(context, links, AboutInfo.source),
          icon: const Icon(Icons.code),
          label: Text(l10n.sourceCode),
        ),
        OutlinedButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: l10n.appTitle,
            applicationVersion: AboutInfo.version,
          ),
          child: Text(l10n.licenses),
        ),
      ],
    );
  }
}
