import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/adaptive_grid.dart';
import '../../../../shared/l10n.dart';
import '../../domain/device_info.dart';

/// Battery, storage, RAM and Android version.
class InfoCards extends StatelessWidget {
  const InfoCards({super.key, required this.info});

  final DeviceInfo? info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = this.info ?? const DeviceInfo();
    return AdaptiveGrid(
      minItemWidth: 170,
      maxColumns: 4,
      children: [
        _battery(l10n, info),
        _storage(l10n, info),
        _memory(l10n, info),
        _android(l10n, info),
      ],
    );
  }

  Widget _battery(AppLocalizations l10n, DeviceInfo info) {
    final level = info.batteryLevel;
    final celsius = info.batteryCelsius;
    return _InfoCard(
      icon: Icons.battery_std,
      label: l10n.batteryTitle,
      value: level == null ? null : l10n.percentValue('$level'),
      detail: [
        if (level != null) info.isCharging ? l10n.charging : l10n.notCharging,
        if (celsius != null) l10n.celsiusValue(celsius.toStringAsFixed(1)),
      ].join(' · '),
    );
  }

  Widget _storage(AppLocalizations l10n, DeviceInfo info) => _capacity(
    l10n,
    icon: Icons.storage,
    label: l10n.storageTitle,
    freeKb: info.storageFreeKb,
    totalKb: info.storageTotalKb,
  );

  Widget _memory(AppLocalizations l10n, DeviceInfo info) => _capacity(
    l10n,
    icon: Icons.memory,
    label: l10n.ramTitle,
    freeKb: info.ramFreeKb,
    totalKb: info.ramTotalKb,
  );

  /// Free space in gigabytes, and its share of the total.
  Widget _capacity(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required int? freeKb,
    required int? totalKb,
  }) {
    // From 100 GB a decimal says little and takes room the card lacks.
    String gigabytes(int kb) {
      final size = kb / (1024 * 1024);
      return size.toStringAsFixed(size < 100 ? 1 : 0);
    }

    final hasShare = freeKb != null && totalKb != null && totalKb > 0;
    return _InfoCard(
      icon: icon,
      label: label,
      value: freeKb == null ? null : l10n.freeGigabytes(gigabytes(freeKb)),
      detail: hasShare
          ? l10n.freeShare('${freeKb * 100 ~/ totalKb}', gigabytes(totalKb))
          : '',
    );
  }

  Widget _android(AppLocalizations l10n, DeviceInfo info) {
    final api = info.apiLevel;
    final abi = info.abi;
    return _InfoCard(
      icon: Icons.android,
      label: l10n.androidTitle,
      value: info.androidVersion,
      detail: api == null || abi == null ? '' : l10n.apiAbi(api, abi),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Row(
                spacing: 8,
                children: [
                  Icon(icon, size: 20),
                  Flexible(child: Text(label, style: text.labelLarge)),
                ],
              ),
              Text(
                value ?? context.l10n.unknownValue,
                style: text.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // Kept even when empty, so that the cards stay the same height.
              Text(
                detail,
                style: text.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
