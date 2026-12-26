import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../devices_controller.dart';

/// The update packages that devices in sideload mode are installing.
class SideloadStatus extends StatelessWidget {
  const SideloadStatus({super.key, required this.sideloads});

  final Iterable<Sideload> sideloads;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (:deviceName, :transfer) in sideloads)
        Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.pageGap),
          child: Card.filled(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TransferStatus(
                transfer: transfer,
                label: context.l10n.sideloading(transfer.name, deviceName),
              ),
            ),
          ),
        ),
    ],
  );
}
