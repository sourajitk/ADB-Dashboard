import 'package:material_ui/material_ui.dart';

import '../../../../shared/dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../domain/batch.dart';
import 'install_progress.dart';

class ResultsCard extends StatelessWidget {
  const ResultsCard({super.key, required this.results});

  final List<BatchResult> results;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.results,
    child: Column(
      children: [
        for (final result in results)
          result.installs.isEmpty
              ? _buildTile(context, result)
              : InstallProgress(key: ValueKey(result.serial), result: result),
      ],
    ),
  );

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
        l10n.resultFailed,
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
                body: result.message.isEmpty ? l10n.noOutput : result.message,
              ),
              child: Text(l10n.viewLog),
            ),
    );
  }
}
