import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../../../apps/domain/apk_install.dart';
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
          for (final install in result.installs) _ApkRow(install: install),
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
      ),
      BatchStatus.succeeded => l10n.installedAll(total),
      BatchStatus.failed => l10n.installedSome(total - failed, failed),
    };
  }
}

class _ApkRow extends StatelessWidget {
  const _ApkRow({required this.install});

  final ApkInstall install;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final needsUser = install.phase == ApkPhase.confirming;
    final color = switch (install.phase) {
      ApkPhase.failed => colors.error,
      ApkPhase.confirming => colors.onTertiaryContainer,
      _ => colors.onSurfaceVariant,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: needsUser ? colors.tertiaryContainer : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          spacing: 12,
          children: [
            SizedBox.square(dimension: 24, child: _buildIcon(colors, color)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    install.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: needsUser ? TextStyle(color: color) : null,
                  ),
                  Semantics(
                    liveRegion: needsUser,
                    child: Text(
                      _describe(context.l10n),
                      style: theme.textTheme.bodySmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(ColorScheme colors, Color color) => switch (install.phase) {
    ApkPhase.waiting => Icon(Icons.schedule, color: color),
    ApkPhase.copying => _spinner(install.stats?.fraction),
    ApkPhase.installing || ApkPhase.takingLong => _spinner(null),
    ApkPhase.confirming => Icon(Icons.touch_app_outlined, color: color),
    ApkPhase.done => Icon(Icons.check_circle_outline, color: colors.primary),
    ApkPhase.failed => Icon(Icons.error_outline, color: color),
  };

  Widget _spinner(double? value) => Padding(
    padding: const EdgeInsets.all(2),
    child: CircularProgressIndicator(value: value, strokeWidth: 3),
  );

  String _describe(AppLocalizations l10n) {
    final stats = install.stats;
    final error = install.error;
    return switch (install.phase) {
      ApkPhase.waiting => l10n.apkWaiting,
      ApkPhase.copying =>
        stats == null
            ? l10n.apkCopying
            : l10n.apkCopyingStats(describeCopy(l10n, stats)),
      ApkPhase.installing => l10n.toolInstalling,
      ApkPhase.takingLong => l10n.apkTakingLong,
      ApkPhase.confirming => l10n.apkConfirm,
      ApkPhase.done => l10n.apkInstalled,
      ApkPhase.failed =>
        error == null ? l10n.resultFailed : describeError(l10n, error),
    };
  }
}
