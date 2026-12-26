import 'package:material_ui/material_ui.dart';

import '../core/transfer.dart';
import '../l10n/app_localizations.dart';
import 'byte_size.dart';
import 'l10n.dart';
import 'monospace.dart';

/// What is being copied, how far it has got and how fast.
class TransferStatus extends StatelessWidget {
  const TransferStatus({super.key, required this.transfer, this.label});

  final Transfer transfer;

  /// Says what is happening, if it is not simply "Copying …".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Transfer(:name, :index, :count, :stats) = transfer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(
              label ??
                  (count > 1
                      ? l10n.copyingOfMany(name, index, count)
                      : l10n.copying(name)),
            ),
            if (stats != null)
              Text(describeCopy(l10n, stats), style: monospace),
          ],
        ),
        LinearProgressIndicator(value: stats?.fraction),
      ],
    );
  }
}

/// "63% · 24 MB of 38 MB · 11 MB/s", with whatever is known.
String describeCopy(AppLocalizations l10n, CopyStats stats) {
  final CopyStats(:copied, :total, :fraction, :isEstimate) = stats;
  final size = formatBytes(l10n, copied);
  final amount = total == null
      ? size
      : l10n.copiedOfTotal(size, formatBytes(l10n, total));
  final progress = switch (fraction) {
    null => amount,
    final share when isEstimate => l10n.aboutPercent(wholePercent(share)),
    final share => l10n.percentAndAmount(wholePercent(share), amount),
  };
  final speed = stats.bytesPerSecond;
  return speed == null
      ? progress
      : l10n.transferStats(
          progress,
          l10n.perSecond(formatBytes(l10n, speed.round())),
        );
}

/// [fraction] in whole percents, rounded down so that 100 means finished.
int wholePercent(double fraction) => (fraction * 100).floor();
