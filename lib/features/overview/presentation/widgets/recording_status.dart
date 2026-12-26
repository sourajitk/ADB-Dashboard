import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/transfer_status.dart';
import '../screen_recorder.dart';

/// How far saving this device's screen recording is; nothing otherwise.
class RecordingStatus extends StatelessWidget {
  const RecordingStatus({
    super.key,
    required this.recorder,
    required this.serial,
  });

  final ScreenRecorder recorder;
  final String serial;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: recorder,
    builder: (context, _) {
      final saving = recorder.of(serial)?.saving;
      return saving == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(top: AppDimensions.pageGap),
              child: Card.filled(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TransferStatus(
                    transfer: saving,
                    label: context.l10n.savingFile(saving.name),
                  ),
                ),
              ),
            );
    },
  );
}
