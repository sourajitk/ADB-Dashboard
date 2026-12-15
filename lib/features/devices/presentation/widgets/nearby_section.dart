import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../domain/mdns_service.dart';
import '../devices_controller.dart';

/// Wireless-debugging services that are visible but not connected.
class NearbySection extends StatelessWidget {
  const NearbySection({
    super.key,
    required this.controller,
    required this.onPair,
  });

  final DevicesController controller;
  final VoidCallback onPair;

  @override
  Widget build(BuildContext context) {
    if (controller.nearby.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.nearbyTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final service in controller.nearby) _tile(context, service),
      ],
    );
  }

  Widget _tile(BuildContext context, MdnsService service) {
    final l10n = context.l10n;
    return Card.outlined(
      child: ListTile(
        leading: const Icon(Icons.wifi_find),
        title: Text(service.name),
        subtitle: Text(
          '${service.address} · '
          '${service.isConnect ? l10n.readyToConnect : l10n.waitingToPair}',
        ),
        trailing: SizedBox(
          width: AppDimensions.cellButtonWidth,
          child: service.isConnect
              ? FilledButton(
                  onPressed: () =>
                      report(context, controller.connect(service.address)),
                  child: Text(l10n.connect),
                )
              : OutlinedButton(onPressed: onPair, child: Text(l10n.pair)),
        ),
      ),
    );
  }
}
