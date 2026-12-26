// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ADB Dashboard';

  @override
  String get navDevices => 'Devices';

  @override
  String get navApps => 'Apps';

  @override
  String get navFiles => 'Files';

  @override
  String get navAppsAndFiles => 'Apps & files';

  @override
  String get navMonitor => 'Monitor';

  @override
  String get navLogcat => 'Logcat';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get remove => 'Delete';

  @override
  String get errorAdbNotFound => 'adb could not be started.';

  @override
  String get errorTimedOut => 'adb took too long to answer.';

  @override
  String errorCommand(String detail) {
    return 'adb reported a problem: $detail';
  }

  @override
  String get errorCommandUnknown => 'adb reported a problem.';

  @override
  String get searchDevices => 'Search devices';

  @override
  String get connectByIp => 'Connect by IP';

  @override
  String get pairDevice => 'Pair device';

  @override
  String get filterAll => 'All';

  @override
  String get filterWifi => 'Wi-Fi';

  @override
  String get filterUsb => 'USB';

  @override
  String get filterEmulators => 'Emulators';

  @override
  String get restartServer => 'Restart server';

  @override
  String get columnDevice => 'Device';

  @override
  String get columnSerial => 'Serial number';

  @override
  String get copySerial => 'Copy serial number';

  @override
  String get serialCopied => 'Serial number copied.';

  @override
  String get columnLink => 'Link';

  @override
  String get columnStatus => 'Status';

  @override
  String get columnAction => 'Action';

  @override
  String get linkEmulator => 'Local';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusUnauthorized => 'Unauthorized';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusNoPermissions => 'No permissions';

  @override
  String get statusRecovery => 'Recovery';

  @override
  String get statusSideload => 'Sideload';

  @override
  String get statusOther => 'Not ready';

  @override
  String androidVersion(String version, String api) {
    return 'Android $version · API $api';
  }

  @override
  String get disconnect => 'Disconnect';

  @override
  String get goWireless => 'Go wireless';

  @override
  String get howToFix => 'How to fix';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get nearbyTitle => 'Nearby on this network';

  @override
  String get readyToConnect => 'Ready to connect';

  @override
  String get waitingToPair => 'Waiting to pair';

  @override
  String get connect => 'Connect';

  @override
  String get pair => 'Pair';

  @override
  String get lastCommand => 'Last command';

  @override
  String get searchingTitle => 'Checking for devices on your network…';

  @override
  String get searchingBody =>
      'Phones plugged in over USB and phones with Wireless debugging turned on will appear here.';

  @override
  String get noDevicesTitle => 'No devices yet';

  @override
  String get noDevicesBody =>
      'Plug in over USB, or pair wirelessly. Developer options must be turned on first.';

  @override
  String get noMatches => 'No devices match.';

  @override
  String get adbMissingTitle => 'ADB not found';

  @override
  String get adbMissingBody =>
      'Install Android platform-tools, or point to the adb program on this computer.';

  @override
  String get locateAdb => 'Locate adb';

  @override
  String get fixUnauthorizedTitle => 'Approve this computer';

  @override
  String get fixUnauthorizedBody =>
      'Unlock the phone and tap Allow on the USB debugging prompt. No prompt? Revoke USB debugging authorizations in Developer options, then plug in again.';

  @override
  String get fixOfflineTitle => 'Device stopped responding';

  @override
  String get fixOfflineBody =>
      'Unlock the device, check the cable or network, then plug in or pair again.';

  @override
  String get fixPermissionsTitle => 'USB access is blocked';

  @override
  String get fixPermissionsBody =>
      'On Linux, add udev rules for Android devices and add your user to the plugdev group, then plug in again.';

  @override
  String rebootToAndroidTitle(String name) {
    return 'Reboot $name to Android?';
  }

  @override
  String get rebootToAndroidBody =>
      'The device is in recovery. It will restart and start Android normally.';

  @override
  String get sideloadAction => 'Sideload';

  @override
  String sideloadTitle(String file, String name) {
    return 'Install $file on $name?';
  }

  @override
  String get sideloadBody =>
      'The device installs this update package, which can replace its system. Keep it plugged in until it finishes.';

  @override
  String get sideloadSent => 'Update package sent.';

  @override
  String sideloading(String file, String name) {
    return 'Installing $file on $name…';
  }

  @override
  String get fixOtherTitle => 'Device is not ready';

  @override
  String get fixOtherBody =>
      'The device may be in bootloader mode. Restart it normally.';

  @override
  String get addressLabel => 'Address';

  @override
  String get addressHint => '192.168.1.20:5555';

  @override
  String get addressInvalid => 'Enter a host, optionally followed by a port.';

  @override
  String get pairTitle => 'Pair a new device';

  @override
  String get methodQr => 'QR code';

  @override
  String get methodCode => 'Pairing code';

  @override
  String get methodUsb => 'USB to Wi-Fi';

  @override
  String get qrSemantics => 'Pairing QR code';

  @override
  String get qrStep1 => 'Open Developer options on the phone';

  @override
  String get qrStep2 => 'Turn on Wireless debugging';

  @override
  String get qrStep3 => 'Tap “Pair device with QR code”';

  @override
  String get qrStep4 => 'Scan this code';

  @override
  String get qrWaiting => 'Waiting for the phone to scan…';

  @override
  String get codeHelp =>
      'On the phone, tap “Pair device with pairing code”, then copy what it shows.';

  @override
  String get ipLabel => 'IP address';

  @override
  String get portLabel => 'Pairing port';

  @override
  String get codeLabel => 'Six-digit code';

  @override
  String get ipInvalid => 'Enter a valid address.';

  @override
  String get portInvalid => 'Enter a valid port.';

  @override
  String get codeInvalid => 'Enter six digits.';

  @override
  String get pairAndConnect => 'Pair and connect';

  @override
  String get usbHelp =>
      'For Android 10 and older, which has no Wireless debugging. Plug in over USB and accept the debugging prompt first.';

  @override
  String get usbNone => 'No USB device is connected.';

  @override
  String switchDevice(String name) {
    return 'Switch $name to Wi-Fi';
  }

  @override
  String get pairWorking => 'Working…';

  @override
  String get pairedOnly =>
      'Paired. Now use Connect by IP with the address shown on the Wireless debugging screen.';

  @override
  String get pairResultTitle => 'Device connected';

  @override
  String get pairPairedTitle => 'Paired';

  @override
  String get pairReadingDetails => 'Reading device details…';

  @override
  String get detailAndroid => 'Android';

  @override
  String get pairAnother => 'Pair another device';

  @override
  String get openOverview => 'Open overview';

  @override
  String get sameNetwork =>
      'Both devices must be on the same network. Guest Wi-Fi often blocks discovery.';

  @override
  String get deviceLabel => 'Device';

  @override
  String get noDeviceTitle => 'No device connected';

  @override
  String get noDeviceBody => 'Connect or pair a device to use this page.';

  @override
  String get userApps => 'User apps';

  @override
  String get systemApps => 'System';

  @override
  String get searchApps => 'Search apps';

  @override
  String get installApk => 'Install APK';

  @override
  String get noApps => 'No apps found.';

  @override
  String get selectApp => 'Select an app to see its details.';

  @override
  String get debuggable => 'Debuggable';

  @override
  String get running => 'Running';

  @override
  String userAppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count user apps',
      one: '1 user app',
    );
    return '$_temp0';
  }

  @override
  String systemAppCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count system apps',
      one: '1 system app',
    );
    return '$_temp0';
  }

  @override
  String get columnApp => 'App';

  @override
  String get columnVersion => 'Version';

  @override
  String get columnSize => 'Size';

  @override
  String get notAvailable => '—';

  @override
  String debuggablePackage(String package) {
    return '$package · debuggable';
  }

  @override
  String get restart => 'Restart';

  @override
  String get allowed => 'Allowed';

  @override
  String get denied => 'Denied';

  @override
  String launchApp(String name) {
    return 'Launch $name';
  }

  @override
  String get forceStop => 'Force stop';

  @override
  String get clearData => 'Clear data';

  @override
  String get saveApk => 'Save APK';

  @override
  String get uninstall => 'Uninstall';

  @override
  String get permissions => 'Permissions';

  @override
  String get noPermissions => 'This app has no runtime permissions.';

  @override
  String get deepLink => 'Test a deep link';

  @override
  String get deepLinkHint => 'example://product/42';

  @override
  String get openOnDevice => 'Open on device';

  @override
  String clearDataTitle(String name) {
    return 'Clear data for $name?';
  }

  @override
  String get clearDataBody =>
      'This permanently removes the app\'s accounts, settings and files from the device.';

  @override
  String uninstallTitle(String name) {
    return 'Uninstall $name?';
  }

  @override
  String get uninstallBody =>
      'The app and its data are removed from the device.';

  @override
  String get actionDone => 'Done.';

  @override
  String get columnName => 'Name';

  @override
  String get columnModified => 'Modified';

  @override
  String get shortcutDownload => 'Download';

  @override
  String get shortcutPictures => 'Pictures';

  @override
  String get shortcutMovies => 'Movies';

  @override
  String get shortcutInternal => 'Internal storage';

  @override
  String get shortcutAppData => 'App data (debuggable)';

  @override
  String get dropHint => 'Drop to upload to this folder';

  @override
  String get copyPath => 'Copy path';

  @override
  String get pathCopied => 'Path copied.';

  @override
  String get noDebuggableApps => 'No debuggable apps.';

  @override
  String moreActions(String name) {
    return 'More actions for $name';
  }

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get upFolder => 'Up one folder';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderName => 'Folder name';

  @override
  String get nameInvalid => 'Names cannot be empty or contain “/”.';

  @override
  String get create => 'Create';

  @override
  String get upload => 'Upload';

  @override
  String get back => 'Back';

  @override
  String get forward => 'Forward';

  @override
  String get open => 'Open';

  @override
  String get rename => 'Rename';

  @override
  String renameTitle(String name) {
    return 'Rename $name';
  }

  @override
  String get newName => 'New name';

  @override
  String get nameTaken => 'That name is already used in this folder.';

  @override
  String get copyFiles => 'Copy';

  @override
  String get cutFiles => 'Cut';

  @override
  String get pasteHere => 'Paste here';

  @override
  String get downloadFiles => 'Download';

  @override
  String get details => 'Details';

  @override
  String get detailPath => 'Path';

  @override
  String get detailCalculating => 'Calculating…';

  @override
  String get selectAll => 'Select all';

  @override
  String selectItem(String name) {
    return 'Select $name';
  }

  @override
  String get clearSelection => 'Clear selection';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String selectedWithSize(String selected, String size) {
    return '$selected · $size';
  }

  @override
  String clipboardCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to copy',
      one: '1 item to copy',
    );
    return '$_temp0';
  }

  @override
  String clipboardMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to move',
      one: '1 item to move',
    );
    return '$_temp0';
  }

  @override
  String get clipboardHint => 'Open the folder to put it in, then paste.';

  @override
  String deleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items?',
      one: 'Delete 1 item?',
    );
    return '$_temp0';
  }

  @override
  String replaceTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Replace $count items?',
      one: 'Replace 1 item?',
    );
    return '$_temp0';
  }

  @override
  String replaceBody(String names) {
    return 'Already in this folder: $names';
  }

  @override
  String get replace => 'Replace';

  @override
  String get filterFolder => 'Filter names';

  @override
  String get noFileMatches => 'Nothing here matches the filter.';

  @override
  String get showHidden => 'Show hidden files';

  @override
  String get hideHidden => 'Hide hidden files';

  @override
  String get sortedAscending => 'Sorted ascending';

  @override
  String get sortedDescending => 'Sorted descending';

  @override
  String get emptyFolderHint => 'Drop files here to upload them.';

  @override
  String get unauthorizedDevice => 'Unauthorized device';

  @override
  String get emptyFolder => 'This folder is empty.';

  @override
  String copying(String name) {
    return 'Copying $name…';
  }

  @override
  String copyingOfMany(String name, int index, int count) {
    return 'Copying $name ($index of $count)…';
  }

  @override
  String copiedOfTotal(String copied, String total) {
    return '$copied of $total';
  }

  @override
  String percentAndAmount(int percent, String amount) {
    return '$percent% · $amount';
  }

  @override
  String aboutPercent(int percent) {
    return 'About $percent%';
  }

  @override
  String transferStats(String amount, String speed) {
    return '$amount · $speed';
  }

  @override
  String perSecond(String size) {
    return '$size/s';
  }

  @override
  String bytesValue(String value) {
    return '$value B';
  }

  @override
  String kilobytesValue(String value) {
    return '$value KB';
  }

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteBody =>
      'This cannot be undone. Folders are deleted with everything inside.';

  @override
  String get searchLog => 'Filter by tag or message';

  @override
  String get minLevel => 'Minimum level';

  @override
  String get levelVerbose => 'Verbose';

  @override
  String get levelDebug => 'Debug';

  @override
  String get levelInfo => 'Info';

  @override
  String get levelWarning => 'Warning';

  @override
  String get levelError => 'Error';

  @override
  String get levelFatal => 'Fatal';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get clearLog => 'Clear view';

  @override
  String get logEnded => 'The log stream ended.';

  @override
  String get logEmpty => 'Waiting for log lines…';

  @override
  String get logDetails => 'Log entry';

  @override
  String get navOverview => 'Overview';

  @override
  String get navControls => 'Controls';

  @override
  String get navPerformance => 'Performance';

  @override
  String get navBatch => 'Batch';

  @override
  String get mirrorScreen => 'Mirror screen';

  @override
  String get screenshot => 'Screenshot';

  @override
  String get recordScreen => 'Record';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get reboot => 'Reboot';

  @override
  String get scrcpyMissing =>
      'Mirroring needs scrcpy. Install it, then try again.';

  @override
  String get screenshotSaved => 'Screenshot saved.';

  @override
  String get recordingSaved => 'Recording saved.';

  @override
  String stopRecordingAt(String time) {
    return 'Stop recording · $time';
  }

  @override
  String get savingRecording => 'Saving…';

  @override
  String savingFile(String name) {
    return 'Saving $name…';
  }

  @override
  String get rebootBody => 'Unsaved work in open apps is lost.';

  @override
  String get batteryTitle => 'Battery';

  @override
  String get charging => 'Charging';

  @override
  String get notCharging => 'Not charging';

  @override
  String get storageTitle => 'Storage';

  @override
  String get ramTitle => 'RAM';

  @override
  String get androidTitle => 'Android';

  @override
  String get unknownValue => 'Unknown';

  @override
  String get filesCardTitle => 'Install or send a file';

  @override
  String get filesCardBody =>
      'Files are copied to the Download folder on the device.';

  @override
  String get sendFile => 'Send file';

  @override
  String get fileSent => 'File sent.';

  @override
  String get quickShell => 'Quick shell';

  @override
  String get shellHint => 'Type a command, for example: getprop';

  @override
  String get runCommand => 'Run command';

  @override
  String get shellEmpty => 'Output appears here.';

  @override
  String get recentLog => 'Recent log';

  @override
  String get openLogcat => 'Open logcat';

  @override
  String get screenInput => 'Screen and input';

  @override
  String get settingDarkTheme => 'Dark theme';

  @override
  String get settingLayoutBounds => 'Show layout bounds';

  @override
  String get settingShowTaps => 'Show taps';

  @override
  String get settingStayAwake => 'Stay awake while charging';

  @override
  String get settingNoAnimations => 'Turn off animations';

  @override
  String get settingBatterySaver => 'Battery saver';

  @override
  String get simulate => 'Simulate';

  @override
  String get resolutionLabel => 'Resolution';

  @override
  String get resolutionInvalid => 'Use width x height, such as 1080x2400.';

  @override
  String get densityLabel => 'Density (dpi)';

  @override
  String get densityInvalid => 'Enter 72 to 1000.';

  @override
  String get apply => 'Apply';

  @override
  String get reset => 'Reset';

  @override
  String get unplugged => 'Unplugged';

  @override
  String get applyBattery => 'Apply fake level';

  @override
  String get restoreBattery => 'Restore real battery';

  @override
  String get portForwarding => 'Port forwarding';

  @override
  String get addRule => 'Add rule';

  @override
  String get directionLabel => 'Direction';

  @override
  String get toDevice => 'Computer → device';

  @override
  String get toComputer => 'Device → computer';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String get socketHint => 'tcp:8081';

  @override
  String get socketInvalid => 'Use a form such as tcp:8081.';

  @override
  String get add => 'Add';

  @override
  String get noRules => 'No port rules.';

  @override
  String get cpuTitle => 'CPU';

  @override
  String get memoryTitle => 'App memory';

  @override
  String get fpsTitle => 'Frames per second';

  @override
  String get noForegroundApp => 'No app is on screen.';

  @override
  String get now => 'now';

  @override
  String get noData => 'No data';

  @override
  String get showTable => 'Show table';

  @override
  String get showCharts => 'Show charts';

  @override
  String get columnTime => 'Time';

  @override
  String get topProcesses => 'Top processes';

  @override
  String get columnProcess => 'Process';

  @override
  String get columnPid => 'PID';

  @override
  String get columnMemory => 'Memory';

  @override
  String get chooseDevices => '1. Choose devices';

  @override
  String get chooseAction => '2. Choose action';

  @override
  String get actionInstall => 'Install APKs';

  @override
  String get chooseApks => 'Choose APKs';

  @override
  String removeApk(String name) {
    return 'Remove $name';
  }

  @override
  String get apkWaiting => 'Waiting for its turn';

  @override
  String get apkCopying => 'Step 1 of 2: copying the APK to the device…';

  @override
  String apkCopyingStats(String stats) {
    return 'Step 1 of 2: copying the APK to the device · $stats';
  }

  @override
  String get apkInstalling =>
      'Step 2 of 2: Android is checking and installing the app. It does not say how far it is.';

  @override
  String get apkTakingLong =>
      'Step 2 of 2: still installing. A large app can take a few minutes, but look at the device too: it may be asking you to confirm.';

  @override
  String get apkConfirm =>
      'Waiting for you: unlock the device and confirm the installation on its screen.';

  @override
  String get apkInstalled =>
      'Installed. The app is ready to open on the device.';

  @override
  String apkInstalledNamed(String name) {
    return '$name is installed on the device.';
  }

  @override
  String apkNotInstalled(String name) {
    return '$name was not installed';
  }

  @override
  String apkFailureDetail(String advice, String reason) {
    return '$advice ($reason)';
  }

  @override
  String get apkDowngrade =>
      'The device already has a newer version of this app. To go back to this one, uninstall the app first; that removes its data.';

  @override
  String get apkDifferentSignature =>
      'The device has this app from a different source, signed with another key. Uninstall that one first; that removes its data.';

  @override
  String get apkNoSpace =>
      'The device does not have enough free storage. Free some up, then try again.';

  @override
  String get apkNeedsNewerAndroid =>
      'This app needs a newer version of Android than the device has.';

  @override
  String get apkMadeForOldAndroid =>
      'This app was made for a version of Android that the device no longer accepts. Look for a newer version of the app.';

  @override
  String get apkWrongProcessor =>
      'This APK is for a different kind of processor. Look for the one that matches the ABI on the Overview page.';

  @override
  String get apkIncompleteApp =>
      'This APK is only one part of a split app and cannot be installed alone. Look for a single, complete APK.';

  @override
  String get apkNotAllowed =>
      'The device did not allow the installation. Accept it on the screen. Some phones also need “Install via USB” turned on in Developer options.';

  @override
  String get apkCancelled =>
      'The installation was cancelled on the device. Try again and confirm it there.';

  @override
  String get apkBlockedByCheck =>
      'The device’s app check, such as Google Play Protect, blocked this app or did not finish.';

  @override
  String get apkDamagedFile =>
      'This file is damaged or not a valid APK. Download it again.';

  @override
  String get apkUnsigned =>
      'This APK is not signed properly, and Android only installs signed apps.';

  @override
  String get apkTestOnly =>
      'This is a test build, which Android does not install this way. Use a release build of the app.';

  @override
  String get apkConflictsWithApp =>
      'Another app on the device already provides something this app defines. Uninstall that app first.';

  @override
  String get apkMissingFeature =>
      'This app needs hardware or software that the device does not have.';

  @override
  String get apkDisconnected =>
      'The connection to the device was lost. Reconnect it, then try again.';

  @override
  String get apkNoAnswer =>
      'The device did not finish in time. It may still be waiting for you to confirm on its screen.';

  @override
  String get apkRefused => 'Android refused to install this app.';

  @override
  String installingOfMany(int index, int count, int percent) {
    return 'Installing $index of $count · $percent%';
  }

  @override
  String installedAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count installed',
      one: 'Installed',
    );
    return '$_temp0';
  }

  @override
  String installedSome(int installed, int failed) {
    return '$installed installed, $failed failed';
  }

  @override
  String batchProgress(int percent, int finished, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$finished of $total devices done',
      one: '$finished of 1 device done',
    );
    return '$percent% · $_temp0';
  }

  @override
  String get commandLabel => 'Command';

  @override
  String get savedCommands => 'Saved commands';

  @override
  String get newSavedCommand => 'New saved command';

  @override
  String get commandName => 'Name';

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get noSavedCommands => 'No saved commands yet.';

  @override
  String get save => 'Save';

  @override
  String get results => 'Results';

  @override
  String get resultRunning => 'Running';

  @override
  String get resultSucceeded => 'Done';

  @override
  String get resultFailed => 'Failed';

  @override
  String get viewLog => 'View log';

  @override
  String get columnResult => 'Result';

  @override
  String get noOutput => 'No output.';

  @override
  String get rebootManyTitle => 'Reboot the selected devices?';

  @override
  String rebootTitle(String name) {
    return 'Reboot $name?';
  }

  @override
  String ranCommand(String command) {
    return 'Ran: $command';
  }

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String celsiusValue(String value) {
    return '$value °C';
  }

  @override
  String gigabytesValue(String value) {
    return '$value GB';
  }

  @override
  String freeGigabytes(String size) {
    return '$size GB free';
  }

  @override
  String freeShare(String percent, String total) {
    return '$percent% free of $total GB';
  }

  @override
  String megabytesValue(String value) {
    return '$value MB';
  }

  @override
  String apiAbi(String api, String abi) {
    return 'API $api · $abi';
  }

  @override
  String batteryLevelLabel(int level) {
    return 'Fake battery level: $level%';
  }

  @override
  String removeRuleFor(String from) {
    return 'Remove rule from $from';
  }

  @override
  String removeCommandFor(String name) {
    return 'Delete command $name';
  }

  @override
  String runCommandFor(String name) {
    return 'Run $name';
  }

  @override
  String measuringApp(String package) {
    return 'Measuring $package';
  }

  @override
  String secondsAgo(int seconds) {
    return '$seconds s ago';
  }

  @override
  String runOnDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Run on $count devices',
      one: 'Run on 1 device',
      zero: 'Run on no devices',
    );
    return '$_temp0';
  }

  @override
  String get navSettings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get adbProgram => 'ADB program';

  @override
  String get adbChosen => 'Chosen by you.';

  @override
  String get adbDetected => 'Found automatically.';

  @override
  String get useDetectedAdb => 'Find automatically';

  @override
  String get author => 'Author';

  @override
  String get portfolio => 'Portfolio';

  @override
  String get donate => 'Donate';

  @override
  String get sourceCode => 'Source code';

  @override
  String get appDescription =>
      'Connect, inspect and control your Android devices from your computer.';

  @override
  String get licenses => 'Open source licenses';

  @override
  String get appUpdateCheck => 'Check for app updates';

  @override
  String get appUpdateGet => 'Get the update';

  @override
  String get appUpToDate => 'You have the latest version.';

  @override
  String get appUpdateFailed =>
      'Could not check for updates. Check your connection and try again.';

  @override
  String get linkFailed => 'The link could not be opened.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get oledBlack => 'OLED black';

  @override
  String get oledBlackHelp => 'Pure black backgrounds in the dark theme.';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get paletteLavender => 'Lavender';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteCoral => 'Coral';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get paletteTeal => 'Teal';

  @override
  String get appIcons => 'App icons';

  @override
  String get guideTitle => 'Welcome! Let’s connect your first device.';

  @override
  String get guideIntro =>
      'Get the phone ready once, then connect it with a cable or over Wi-Fi.';

  @override
  String get guideStep1 =>
      'Open Settings, then About phone, and tap Build number seven times to turn on Developer options.';

  @override
  String get guideStep2 => 'Open Developer options and turn on USB debugging.';

  @override
  String get guideStep3 => 'Connect the phone in one of these ways:';

  @override
  String get guideCableTitle => 'With a cable';

  @override
  String get guideCableBody =>
      'Plug the phone in and tap Allow when it asks to trust this computer.';

  @override
  String get guideWirelessTitle => 'Over Wi-Fi (Android 11 and newer)';

  @override
  String get guideWirelessBody =>
      'Turn on Wireless debugging in Developer options, keep the phone and this computer on the same network, then choose Pair device.';

  @override
  String get guideOlderNote =>
      'On Android 10 and older, plug in first, then choose Go wireless on the Devices page.';

  @override
  String get guideDone => 'Got it';

  @override
  String get settingsGuideTitle => 'Getting started';

  @override
  String get settingsGuideBody =>
      'Shown the first time the app opens: how to get a phone ready and connected.';

  @override
  String get showGuide => 'Show the guide';

  @override
  String get iconCacheHelp =>
      'Icons are copied from devices and kept on this computer, so that they load quickly.';

  @override
  String get clearIconCache => 'Clear icon cache';

  @override
  String get iconCacheCleared => 'Icon cache cleared.';

  @override
  String get iconCacheFailed => 'The icon cache could not be cleared.';

  @override
  String get toolsTitle => 'Tools';

  @override
  String get toolsIntro =>
      'Android Debugging Bridge (ADB) is needed to communicate with your Android device. Scrcpy is needed to allow screen mirroring to work. Download them here.';

  @override
  String get toolAdbName => 'adb';

  @override
  String get toolAdbRole => 'Talks to your phone';

  @override
  String get toolScrcpyName => 'scrcpy';

  @override
  String get toolScrcpyRole => 'Shows and controls the phone’s screen';

  @override
  String toolVersion(String version) {
    return 'Version $version';
  }

  @override
  String get toolNotDownloaded => 'Not downloaded yet';

  @override
  String get toolUpToDate => 'Up to date';

  @override
  String toolUpdateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String get toolUnsupported => 'No download is offered for this computer.';

  @override
  String get toolChecking => 'Checking…';

  @override
  String get toolDownloading => 'Downloading…';

  @override
  String toolDownloadingStats(String stats) {
    return 'Downloading · $stats';
  }

  @override
  String get toolInstalling => 'Installing…';

  @override
  String get toolDownload => 'Download';

  @override
  String get toolUpdate => 'Update';

  @override
  String get toolsCheck => 'Check for updates';

  @override
  String get toolsDownloadAll => 'Download all';

  @override
  String get toolsUpdateAll => 'Update all';

  @override
  String get toolsSources =>
      'Downloads Android Debugging Bridge (ADB) and Scrcpy from Google and GitHub respectively. ';

  @override
  String toolsFolder(String folder) {
    return 'Saved in $folder';
  }

  @override
  String get toolFailureNetwork =>
      'The download site could not be reached. Check your connection and try again.';

  @override
  String get toolFailureNoChecksum =>
      'No checksum is published for this version, so it was not downloaded.';

  @override
  String get toolFailureChecksumMismatch =>
      'The download did not match its checksum and was deleted.';

  @override
  String get toolFailureDamagedArchive => 'The download could not be unpacked.';

  @override
  String get toolFailureStorage =>
      'The tool could not be saved on this computer.';

  @override
  String get adbDownloaded => 'Downloaded by this app.';

  @override
  String get guideComputerHeading => 'On this computer';

  @override
  String get guidePhoneHeading => 'On the phone';

  @override
  String get guideToolsBody =>
      'The app needs adb to talk to phones, and scrcpy to show their screens. Download them now, or skip this to use the ones already installed.';
}
