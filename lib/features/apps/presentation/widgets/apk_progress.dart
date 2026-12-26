import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../../domain/apk_install.dart';
import 'install_messages.dart';

/// One APK on its way to a device: its name, and which phase it is in. Stands
/// out while the device waits for the user.
class ApkProgress extends StatelessWidget {
  const ApkProgress({super.key, required this.install});

  final ApkInstall install;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = theme.extension<StatusColors>()!;
    final needsUser = install.phase == ApkPhase.confirming;
    final color = switch (install.phase) {
      ApkPhase.failed => colors.error,
      ApkPhase.confirming => status.onWarning,
      _ => colors.onSurfaceVariant,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: needsUser ? status.warning : null,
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
      ApkPhase.installing => l10n.apkInstalling,
      ApkPhase.takingLong => l10n.apkTakingLong,
      ApkPhase.confirming => l10n.apkConfirm,
      ApkPhase.done => l10n.apkInstalled,
      ApkPhase.failed =>
        error == null ? l10n.resultFailed : describeInstallError(l10n, error),
    };
  }
}
