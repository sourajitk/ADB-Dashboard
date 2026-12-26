import 'package:material_ui/material_ui.dart';

import '../../../../app/services.dart';
import '../../../../shared/dialogs.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/page_layout.dart';
import '../../../devices/domain/device.dart';
import '../../../devices/presentation/devices_controller.dart';
import '../overview_controller.dart';

/// The header buttons of the overview page.
List<Widget> overviewActions(
  BuildContext context, {
  required OverviewController overview,
  required AppServices services,
  required DevicesController devices,
}) {
  final l10n = context.l10n;
  final device = devices.selected;
  return [
    HeaderButton(
      child: FilledButton.icon(
        onPressed: () => _mirror(context, overview),
        icon: const Icon(Icons.cast),
        label: Text(l10n.mirrorScreen),
      ),
    ),
    HeaderButton(
      child: OutlinedButton.icon(
        onPressed: overview.isBusy
            ? null
            : () => _screenshot(context, overview, services),
        icon: const Icon(Icons.photo_camera_outlined),
        label: Text(l10n.screenshot),
      ),
    ),
    HeaderButton(
      child: _RecordButton(serial: overview.serial, services: services),
    ),
    HeaderButton(
      child: OutlinedButton.icon(
        onPressed: overview.isBusy
            ? null
            : () => _reboot(context, overview, device?.name ?? ''),
        icon: const Icon(Icons.restart_alt),
        label: Text(l10n.reboot),
      ),
    ),
    if (device != null && device.link == DeviceLink.wifi)
      HeaderButton(
        child: OutlinedButton.icon(
          onPressed: () => report(context, devices.disconnect(device)),
          icon: const Icon(Icons.link_off),
          label: Text(l10n.disconnect),
        ),
      ),
  ];
}

Future<void> _mirror(BuildContext context, OverviewController overview) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.scrcpyMissing;
  if (!await overview.mirror() && messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

Future<void> _screenshot(
  BuildContext context,
  OverviewController overview,
  AppServices services,
) async {
  final directory = await services.dialogs.pickDirectory();
  if (directory != null && context.mounted) {
    await report(
      context,
      overview.screenshot(directory),
      success: context.l10n.screenshotSaved,
    );
  }
}

Future<void> _reboot(
  BuildContext context,
  OverviewController overview,
  String name,
) async {
  final l10n = context.l10n;
  final confirmed = await confirm(
    context,
    title: l10n.rebootTitle(name),
    body: l10n.rebootBody,
    action: l10n.reboot,
  );
  if (confirmed && context.mounted) {
    await report(context, overview.reboot());
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.serial, required this.services});

  final String serial;
  final AppServices services;

  Future<void> _start(BuildContext context) async {
    final directory = await services.dialogs.pickDirectory();
    if (directory != null && context.mounted) {
      await report(
        context,
        services.recorder.record(serial, directory),
        success: context.l10n.recordingSaved,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: services.recorder,
    builder: (context, _) {
      final l10n = context.l10n;
      final recording = services.recorder.of(serial);
      if (recording == null) {
        return OutlinedButton.icon(
          onPressed: () => _start(context),
          icon: const Icon(Icons.videocam_outlined),
          label: Text(l10n.recordScreen),
        );
      }
      final isSaving = recording.saving != null;
      return OutlinedButton.icon(
        onPressed: isSaving
            ? null
            : () => report(context, services.recorder.stop(serial)),
        icon: Icon(isSaving ? Icons.download : Icons.stop),
        label: Text(
          isSaving
              ? l10n.savingRecording
              : l10n.stopRecordingAt(_clock(recording.elapsed)),
          // Digits of one width keep the button from moving every second.
          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
        ),
      );
    },
  );

  /// Minutes and seconds, as in "1:05".
  String _clock(Duration time) {
    final seconds = time.inSeconds % Duration.secondsPerMinute;
    return '${time.inMinutes}:${'$seconds'.padLeft(2, '0')}';
  }
}
