import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../../../apps/domain/apk_install.dart';
import '../../../apps/presentation/widgets/apk_progress.dart';
import '../../domain/batch.dart';

/// How far one device is with its APKs: a bar for all of them, and a line for
/// each.
class InstallProgress extends StatelessWidget {
  const InstallProgress({super.key, required this.result});

  final BatchResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _summary(context.l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(result.deviceName, style: theme.textTheme.titleSmall),
              Semantics(liveRegion: true, child: Text(summary)),
            ],
          ),
          LinearProgressIndicator(
            value: result.fraction,
            semanticsLabel: summary,
            color: result.status == BatchStatus.failed
                ? theme.colorScheme.error
                : null,
          ),
          for (final install in result.installs) ApkProgress(install: install),
        ],
      ),
    );
  }

  String _summary(AppLocalizations l10n) {
    final total = result.installs.length;
    final finished = result.installs.where((i) => i.phase.isFinished).length;
    final failed = result.installs
        .where((i) => i.phase == ApkPhase.failed)
        .length;
    return switch (result.status) {
      BatchStatus.running => l10n.installingOfMany(
        math.min(finished + 1, total),
        total,
        wholePercent(result.fraction ?? 0),
      ),
      BatchStatus.succeeded => l10n.installedAll(total),
      BatchStatus.failed => l10n.installedSome(total - failed, failed),
    };
  }
}
