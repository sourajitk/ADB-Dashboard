import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/device.dart';

/// What to call [device] where its serial number is shown as well. Until it
/// is authorized a device does not say what model it is.
String deviceLabel(AppLocalizations l10n, Device device) =>
    device.model == null && device.state == DeviceState.unauthorized
    ? l10n.unauthorizedDevice
    : device.name;

IconData deviceIcon(Device device) => switch (device) {
  Device(link: DeviceLink.emulator) => Icons.computer,
  Device(isTablet: true) => Icons.tablet_android,
  _ => Icons.smartphone,
};
