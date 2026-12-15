import 'package:material_ui/material_ui.dart';

import '../core/transfer.dart';
import 'byte_size.dart';
import 'l10n.dart';
import 'monospace.dart';

/// What is being copied, how far it has got and how fast.
class TransferStatus extends StatelessWidget {
  const TransferStatus({super.key, required this.transfer});

  final Transfer transfer;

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
              count > 1
                  ? l10n.copyingOfMany(name, index, count)
                  : l10n.copying(name),
            ),
            if (stats != null)
              Text(_describe(context, stats), style: monospace),
          ],
        ),
        LinearProgressIndicator(value: stats?.fraction),
      ],
    );
  }

  /// "24 MB of 38 MB · 11 MB/s", with whatever is known.
  String _describe(BuildContext context, CopyStats stats) {
    final l10n = context.l10n;
    final copied = formatBytes(l10n, stats.copied);
    final amount = switch (stats.total) {
      final total? => l10n.copiedOfTotal(copied, formatBytes(l10n, total)),
      null => copied,
    };
    final speed = stats.bytesPerSecond;
    return speed == null
        ? amount
        : l10n.transferStats(
            amount,
            l10n.perSecond(formatBytes(l10n, speed.round())),
          );
  }
}
