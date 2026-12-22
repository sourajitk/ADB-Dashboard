import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../domain/batch.dart';

class ResultsCard extends StatelessWidget {
  const ResultsCard({super.key, required this.results});

  final List<BatchResult> results;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.results,
    child: Column(
      children: [for (final result in results) _buildTile(context, result)],
    ),
  );

  String _log(AppLocalizations l10n, BatchResult result) {
    if (result.installs.isNotEmpty) {
      return [
        for (final ApkInstall(:fileName, :error) in result.installs)
          error == null
              ? l10n.apkInstalled(fileName)
              : l10n.apkFailed(fileName, error),
      ].join('\n');
    }
    return result.message.isEmpty ? l10n.noOutput : result.message;
  }

  /// Says how many failed when only some of several APKs did.
  String _failedLabel(AppLocalizations l10n, BatchResult result) {
    final total = result.installs.length;
    final failed = result.installs.where((i) => i.error != null).length;
    return total > 1 ? l10n.apksFailed(failed, total) : l10n.resultFailed;
  }

  Widget _buildTile(BuildContext context, BatchResult result) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    // The label carries the meaning; the icon and color only reinforce it.
    final (icon, color, label) = switch (result.status) {
      BatchStatus.running => (
        Icons.hourglass_empty,
        colors.onSurfaceVariant,
        l10n.resultRunning,
      ),
      BatchStatus.succeeded => (
        Icons.check_circle_outline,
        colors.primary,
        l10n.resultSucceeded,
      ),
      BatchStatus.failed => (
        Icons.error_outline,
        colors.error,
        _failedLabel(l10n, result),
      ),
    };
    return ListTile(
      key: ValueKey(result.serial),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(icon, color: color),
      title: Text(result.deviceName),
      subtitle: Text(label),
      trailing: result.status == BatchStatus.running
          ? null
          : TextButton(
              onPressed: () => showMessage(
                context,
                title: result.deviceName,
                body: _log(l10n, result),
              ),
              child: Text(l10n.viewLog),
            ),
    );
  }
}
