import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../app/theme.dart';
import '../../../../shared/l10n.dart';
import '../../domain/device.dart';

/// Connection state shown with an icon and a word, not color alone.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.state});

  final DeviceState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final status = Theme.of(context).extension<StatusColors>()!;
    final (label, icon, background, foreground) = switch (state) {
      DeviceState.online => (
        l10n.statusOnline,
        Icons.check_circle_outline,
        status.success,
        status.onSuccess,
      ),
      DeviceState.unauthorized => (
        l10n.statusUnauthorized,
        Icons.lock_outline,
        status.warning,
        status.onWarning,
      ),
      DeviceState.offline => (
        l10n.statusOffline,
        Icons.cloud_off,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      DeviceState.noPermissions => (
        l10n.statusNoPermissions,
        Icons.block,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      DeviceState.recovery => (
        l10n.statusRecovery,
        Icons.build_circle_outlined,
        status.warning,
        status.onWarning,
      ),
      DeviceState.sideload => (
        l10n.statusSideload,
        Icons.system_update_alt,
        status.info,
        status.onInfo,
      ),
      DeviceState.other => (
        l10n.statusOther,
        Icons.hourglass_empty,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
    };
    return Container(
      width: AppDimensions.cellButtonWidth,
      height: AppDimensions.controlHeight,
      decoration: BoxDecoration(color: background, borderRadius: appRadius),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Icon(icon, size: 18, color: foreground),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}
