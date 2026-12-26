import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ADB Dashboard'**
  String get appTitle;

  /// No description provided for @navDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get navDevices;

  /// No description provided for @navApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get navApps;

  /// No description provided for @navFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get navFiles;

  /// No description provided for @navAppsAndFiles.
  ///
  /// In en, this message translates to:
  /// **'Apps & files'**
  String get navAppsAndFiles;

  /// No description provided for @navMonitor.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get navMonitor;

  /// No description provided for @navLogcat.
  ///
  /// In en, this message translates to:
  /// **'Logcat'**
  String get navLogcat;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get remove;

  /// No description provided for @errorAdbNotFound.
  ///
  /// In en, this message translates to:
  /// **'adb could not be started.'**
  String get errorAdbNotFound;

  /// No description provided for @errorTimedOut.
  ///
  /// In en, this message translates to:
  /// **'adb took too long to answer.'**
  String get errorTimedOut;

  /// No description provided for @errorCommand.
  ///
  /// In en, this message translates to:
  /// **'adb reported a problem: {detail}'**
  String errorCommand(String detail);

  /// No description provided for @errorCommandUnknown.
  ///
  /// In en, this message translates to:
  /// **'adb reported a problem.'**
  String get errorCommandUnknown;

  /// No description provided for @searchDevices.
  ///
  /// In en, this message translates to:
  /// **'Search devices'**
  String get searchDevices;

  /// No description provided for @connectByIp.
  ///
  /// In en, this message translates to:
  /// **'Connect by IP'**
  String get connectByIp;

  /// No description provided for @pairDevice.
  ///
  /// In en, this message translates to:
  /// **'Pair device'**
  String get pairDevice;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterWifi.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get filterWifi;

  /// No description provided for @filterUsb.
  ///
  /// In en, this message translates to:
  /// **'USB'**
  String get filterUsb;

  /// No description provided for @filterEmulators.
  ///
  /// In en, this message translates to:
  /// **'Emulators'**
  String get filterEmulators;

  /// No description provided for @restartServer.
  ///
  /// In en, this message translates to:
  /// **'Restart server'**
  String get restartServer;

  /// No description provided for @columnDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get columnDevice;

  /// No description provided for @columnSerial.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get columnSerial;

  /// No description provided for @copySerial.
  ///
  /// In en, this message translates to:
  /// **'Copy serial number'**
  String get copySerial;

  /// No description provided for @serialCopied.
  ///
  /// In en, this message translates to:
  /// **'Serial number copied.'**
  String get serialCopied;

  /// No description provided for @columnLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get columnLink;

  /// No description provided for @columnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get columnStatus;

  /// No description provided for @columnAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get columnAction;

  /// No description provided for @linkEmulator.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get linkEmulator;

  /// No description provided for @statusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized'**
  String get statusUnauthorized;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusNoPermissions.
  ///
  /// In en, this message translates to:
  /// **'No permissions'**
  String get statusNoPermissions;

  /// No description provided for @statusRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get statusRecovery;

  /// No description provided for @statusSideload.
  ///
  /// In en, this message translates to:
  /// **'Sideload'**
  String get statusSideload;

  /// No description provided for @statusOther.
  ///
  /// In en, this message translates to:
  /// **'Not ready'**
  String get statusOther;

  /// No description provided for @androidVersion.
  ///
  /// In en, this message translates to:
  /// **'Android {version} · API {api}'**
  String androidVersion(String version, String api);

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @goWireless.
  ///
  /// In en, this message translates to:
  /// **'Go wireless'**
  String get goWireless;

  /// No description provided for @howToFix.
  ///
  /// In en, this message translates to:
  /// **'How to fix'**
  String get howToFix;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby on this network'**
  String get nearbyTitle;

  /// No description provided for @readyToConnect.
  ///
  /// In en, this message translates to:
  /// **'Ready to connect'**
  String get readyToConnect;

  /// No description provided for @waitingToPair.
  ///
  /// In en, this message translates to:
  /// **'Waiting to pair'**
  String get waitingToPair;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @pair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pair;

  /// No description provided for @lastCommand.
  ///
  /// In en, this message translates to:
  /// **'Last command'**
  String get lastCommand;

  /// No description provided for @searchingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking for devices on your network…'**
  String get searchingTitle;

  /// No description provided for @searchingBody.
  ///
  /// In en, this message translates to:
  /// **'Phones plugged in over USB and phones with Wireless debugging turned on will appear here.'**
  String get searchingBody;

  /// No description provided for @noDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'No devices yet'**
  String get noDevicesTitle;

  /// No description provided for @noDevicesBody.
  ///
  /// In en, this message translates to:
  /// **'Plug in over USB, or pair wirelessly. Developer options must be turned on first.'**
  String get noDevicesBody;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No devices match.'**
  String get noMatches;

  /// No description provided for @adbMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'ADB not found'**
  String get adbMissingTitle;

  /// No description provided for @adbMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Install Android platform-tools, or point to the adb program on this computer.'**
  String get adbMissingBody;

  /// No description provided for @locateAdb.
  ///
  /// In en, this message translates to:
  /// **'Locate adb'**
  String get locateAdb;

  /// No description provided for @fixUnauthorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve this computer'**
  String get fixUnauthorizedTitle;

  /// No description provided for @fixUnauthorizedBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock the phone and tap Allow on the USB debugging prompt. No prompt? Revoke USB debugging authorizations in Developer options, then plug in again.'**
  String get fixUnauthorizedBody;

  /// No description provided for @fixOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Device stopped responding'**
  String get fixOfflineTitle;

  /// No description provided for @fixOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock the device, check the cable or network, then plug in or pair again.'**
  String get fixOfflineBody;

  /// No description provided for @fixPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'USB access is blocked'**
  String get fixPermissionsTitle;

  /// No description provided for @fixPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'On Linux, add udev rules for Android devices and add your user to the plugdev group, then plug in again.'**
  String get fixPermissionsBody;

  /// No description provided for @rebootToAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Reboot {name} to Android?'**
  String rebootToAndroidTitle(String name);

  /// No description provided for @rebootToAndroidBody.
  ///
  /// In en, this message translates to:
  /// **'The device is in recovery. It will restart and start Android normally.'**
  String get rebootToAndroidBody;

  /// No description provided for @sideloadAction.
  ///
  /// In en, this message translates to:
  /// **'Sideload'**
  String get sideloadAction;

  /// No description provided for @sideloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Install {file} on {name}?'**
  String sideloadTitle(String file, String name);

  /// No description provided for @sideloadBody.
  ///
  /// In en, this message translates to:
  /// **'The device installs this update package, which can replace its system. Keep it plugged in until it finishes.'**
  String get sideloadBody;

  /// No description provided for @sideloadSent.
  ///
  /// In en, this message translates to:
  /// **'Update package sent.'**
  String get sideloadSent;

  /// No description provided for @sideloading.
  ///
  /// In en, this message translates to:
  /// **'Installing {file} on {name}…'**
  String sideloading(String file, String name);

  /// No description provided for @fixOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Device is not ready'**
  String get fixOtherTitle;

  /// No description provided for @fixOtherBody.
  ///
  /// In en, this message translates to:
  /// **'The device may be in bootloader mode. Restart it normally.'**
  String get fixOtherBody;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.20:5555'**
  String get addressHint;

  /// No description provided for @addressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a host, optionally followed by a port.'**
  String get addressInvalid;

  /// No description provided for @pairTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair a new device'**
  String get pairTitle;

  /// No description provided for @methodQr.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get methodQr;

  /// No description provided for @methodCode.
  ///
  /// In en, this message translates to:
  /// **'Pairing code'**
  String get methodCode;

  /// No description provided for @methodUsb.
  ///
  /// In en, this message translates to:
  /// **'USB to Wi-Fi'**
  String get methodUsb;

  /// No description provided for @qrSemantics.
  ///
  /// In en, this message translates to:
  /// **'Pairing QR code'**
  String get qrSemantics;

  /// No description provided for @qrStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Developer options on the phone'**
  String get qrStep1;

  /// No description provided for @qrStep2.
  ///
  /// In en, this message translates to:
  /// **'Turn on Wireless debugging'**
  String get qrStep2;

  /// No description provided for @qrStep3.
  ///
  /// In en, this message translates to:
  /// **'Tap “Pair device with QR code”'**
  String get qrStep3;

  /// No description provided for @qrStep4.
  ///
  /// In en, this message translates to:
  /// **'Scan this code'**
  String get qrStep4;

  /// No description provided for @qrWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the phone to scan…'**
  String get qrWaiting;

  /// No description provided for @codeHelp.
  ///
  /// In en, this message translates to:
  /// **'On the phone, tap “Pair device with pairing code”, then copy what it shows.'**
  String get codeHelp;

  /// No description provided for @ipLabel.
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get ipLabel;

  /// No description provided for @portLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing port'**
  String get portLabel;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Six-digit code'**
  String get codeLabel;

  /// No description provided for @ipInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid address.'**
  String get ipInvalid;

  /// No description provided for @portInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid port.'**
  String get portInvalid;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter six digits.'**
  String get codeInvalid;

  /// No description provided for @pairAndConnect.
  ///
  /// In en, this message translates to:
  /// **'Pair and connect'**
  String get pairAndConnect;

  /// No description provided for @usbHelp.
  ///
  /// In en, this message translates to:
  /// **'For Android 10 and older, which has no Wireless debugging. Plug in over USB and accept the debugging prompt first.'**
  String get usbHelp;

  /// No description provided for @usbNone.
  ///
  /// In en, this message translates to:
  /// **'No USB device is connected.'**
  String get usbNone;

  /// No description provided for @switchDevice.
  ///
  /// In en, this message translates to:
  /// **'Switch {name} to Wi-Fi'**
  String switchDevice(String name);

  /// No description provided for @pairWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get pairWorking;

  /// No description provided for @pairedOnly.
  ///
  /// In en, this message translates to:
  /// **'Paired. Now use Connect by IP with the address shown on the Wireless debugging screen.'**
  String get pairedOnly;

  /// No description provided for @pairResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Device connected'**
  String get pairResultTitle;

  /// No description provided for @pairPairedTitle.
  ///
  /// In en, this message translates to:
  /// **'Paired'**
  String get pairPairedTitle;

  /// No description provided for @pairReadingDetails.
  ///
  /// In en, this message translates to:
  /// **'Reading device details…'**
  String get pairReadingDetails;

  /// No description provided for @detailAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get detailAndroid;

  /// No description provided for @pairAnother.
  ///
  /// In en, this message translates to:
  /// **'Pair another device'**
  String get pairAnother;

  /// No description provided for @openOverview.
  ///
  /// In en, this message translates to:
  /// **'Open overview'**
  String get openOverview;

  /// No description provided for @sameNetwork.
  ///
  /// In en, this message translates to:
  /// **'Both devices must be on the same network. Guest Wi-Fi often blocks discovery.'**
  String get sameNetwork;

  /// No description provided for @deviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceLabel;

  /// No description provided for @noDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'No device connected'**
  String get noDeviceTitle;

  /// No description provided for @noDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Connect or pair a device to use this page.'**
  String get noDeviceBody;

  /// No description provided for @userApps.
  ///
  /// In en, this message translates to:
  /// **'User apps'**
  String get userApps;

  /// No description provided for @systemApps.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemApps;

  /// No description provided for @searchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get searchApps;

  /// No description provided for @installApk.
  ///
  /// In en, this message translates to:
  /// **'Install APK'**
  String get installApk;

  /// No description provided for @noApps.
  ///
  /// In en, this message translates to:
  /// **'No apps found.'**
  String get noApps;

  /// No description provided for @selectApp.
  ///
  /// In en, this message translates to:
  /// **'Select an app to see its details.'**
  String get selectApp;

  /// No description provided for @debuggable.
  ///
  /// In en, this message translates to:
  /// **'Debuggable'**
  String get debuggable;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @userAppCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 user app} other{{count} user apps}}'**
  String userAppCount(int count);

  /// No description provided for @systemAppCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 system app} other{{count} system apps}}'**
  String systemAppCount(int count);

  /// No description provided for @columnApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get columnApp;

  /// No description provided for @columnVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get columnVersion;

  /// No description provided for @columnSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get columnSize;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get notAvailable;

  /// No description provided for @debuggablePackage.
  ///
  /// In en, this message translates to:
  /// **'{package} · debuggable'**
  String debuggablePackage(String package);

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowed;

  /// No description provided for @denied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get denied;

  /// No description provided for @launchApp.
  ///
  /// In en, this message translates to:
  /// **'Launch {name}'**
  String launchApp(String name);

  /// No description provided for @forceStop.
  ///
  /// In en, this message translates to:
  /// **'Force stop'**
  String get forceStop;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Clear data'**
  String get clearData;

  /// No description provided for @saveApk.
  ///
  /// In en, this message translates to:
  /// **'Save APK'**
  String get saveApk;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @noPermissions.
  ///
  /// In en, this message translates to:
  /// **'This app has no runtime permissions.'**
  String get noPermissions;

  /// No description provided for @deepLink.
  ///
  /// In en, this message translates to:
  /// **'Test a deep link'**
  String get deepLink;

  /// No description provided for @deepLinkHint.
  ///
  /// In en, this message translates to:
  /// **'example://product/42'**
  String get deepLinkHint;

  /// No description provided for @openOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Open on device'**
  String get openOnDevice;

  /// No description provided for @clearDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear data for {name}?'**
  String clearDataTitle(String name);

  /// No description provided for @clearDataBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the app\'s accounts, settings and files from the device.'**
  String get clearDataBody;

  /// No description provided for @uninstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall {name}?'**
  String uninstallTitle(String name);

  /// No description provided for @uninstallBody.
  ///
  /// In en, this message translates to:
  /// **'The app and its data are removed from the device.'**
  String get uninstallBody;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get actionDone;

  /// No description provided for @columnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get columnName;

  /// No description provided for @columnModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get columnModified;

  /// No description provided for @shortcutDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get shortcutDownload;

  /// No description provided for @shortcutPictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get shortcutPictures;

  /// No description provided for @shortcutMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get shortcutMovies;

  /// No description provided for @shortcutInternal.
  ///
  /// In en, this message translates to:
  /// **'Internal storage'**
  String get shortcutInternal;

  /// No description provided for @shortcutAppData.
  ///
  /// In en, this message translates to:
  /// **'App data (debuggable)'**
  String get shortcutAppData;

  /// No description provided for @dropHint.
  ///
  /// In en, this message translates to:
  /// **'Drop to upload to this folder'**
  String get dropHint;

  /// No description provided for @copyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPath;

  /// No description provided for @pathCopied.
  ///
  /// In en, this message translates to:
  /// **'Path copied.'**
  String get pathCopied;

  /// No description provided for @noDebuggableApps.
  ///
  /// In en, this message translates to:
  /// **'No debuggable apps.'**
  String get noDebuggableApps;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions for {name}'**
  String moreActions(String name);

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @upFolder.
  ///
  /// In en, this message translates to:
  /// **'Up one folder'**
  String get upFolder;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @folderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folderName;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Names cannot be empty or contain “/”.'**
  String get nameInvalid;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forward;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename {name}'**
  String renameTitle(String name);

  /// No description provided for @newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newName;

  /// No description provided for @nameTaken.
  ///
  /// In en, this message translates to:
  /// **'That name is already used in this folder.'**
  String get nameTaken;

  /// No description provided for @copyFiles.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyFiles;

  /// No description provided for @cutFiles.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cutFiles;

  /// No description provided for @pasteHere.
  ///
  /// In en, this message translates to:
  /// **'Paste here'**
  String get pasteHere;

  /// No description provided for @downloadFiles.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadFiles;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @detailPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get detailPath;

  /// No description provided for @detailCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get detailCalculating;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectItem.
  ///
  /// In en, this message translates to:
  /// **'Select {name}'**
  String selectItem(String name);

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelection;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 selected} other{{count} selected}}'**
  String selectedCount(int count);

  /// No description provided for @selectedWithSize.
  ///
  /// In en, this message translates to:
  /// **'{selected} · {size}'**
  String selectedWithSize(String selected, String size);

  /// No description provided for @clipboardCopy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to copy} other{{count} items to copy}}'**
  String clipboardCopy(int count);

  /// No description provided for @clipboardMove.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to move} other{{count} items to move}}'**
  String clipboardMove(int count);

  /// No description provided for @clipboardHint.
  ///
  /// In en, this message translates to:
  /// **'Open the folder to put it in, then paste.'**
  String get clipboardHint;

  /// No description provided for @deleteManyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 item?} other{Delete {count} items?}}'**
  String deleteManyTitle(int count);

  /// No description provided for @replaceTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Replace 1 item?} other{Replace {count} items?}}'**
  String replaceTitle(int count);

  /// No description provided for @replaceBody.
  ///
  /// In en, this message translates to:
  /// **'Already in this folder: {names}'**
  String replaceBody(String names);

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @filterFolder.
  ///
  /// In en, this message translates to:
  /// **'Filter names'**
  String get filterFolder;

  /// No description provided for @noFileMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing here matches the filter.'**
  String get noFileMatches;

  /// No description provided for @showHidden.
  ///
  /// In en, this message translates to:
  /// **'Show hidden files'**
  String get showHidden;

  /// No description provided for @hideHidden.
  ///
  /// In en, this message translates to:
  /// **'Hide hidden files'**
  String get hideHidden;

  /// No description provided for @sortedAscending.
  ///
  /// In en, this message translates to:
  /// **'Sorted ascending'**
  String get sortedAscending;

  /// No description provided for @sortedDescending.
  ///
  /// In en, this message translates to:
  /// **'Sorted descending'**
  String get sortedDescending;

  /// No description provided for @emptyFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Drop files here to upload them.'**
  String get emptyFolderHint;

  /// No description provided for @unauthorizedDevice.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized device'**
  String get unauthorizedDevice;

  /// No description provided for @emptyFolder.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get emptyFolder;

  /// No description provided for @copying.
  ///
  /// In en, this message translates to:
  /// **'Copying {name}…'**
  String copying(String name);

  /// No description provided for @copyingOfMany.
  ///
  /// In en, this message translates to:
  /// **'Copying {name} ({index} of {count})…'**
  String copyingOfMany(String name, int index, int count);

  /// No description provided for @copiedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{copied} of {total}'**
  String copiedOfTotal(String copied, String total);

  /// No description provided for @percentAndAmount.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {amount}'**
  String percentAndAmount(int percent, String amount);

  /// No description provided for @aboutPercent.
  ///
  /// In en, this message translates to:
  /// **'About {percent}%'**
  String aboutPercent(int percent);

  /// No description provided for @transferStats.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {speed}'**
  String transferStats(String amount, String speed);

  /// No description provided for @perSecond.
  ///
  /// In en, this message translates to:
  /// **'{size}/s'**
  String perSecond(String size);

  /// No description provided for @bytesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} B'**
  String bytesValue(String value);

  /// No description provided for @kilobytesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String kilobytesValue(String value);

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteTitle(String name);

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Folders are deleted with everything inside.'**
  String get deleteBody;

  /// No description provided for @searchLog.
  ///
  /// In en, this message translates to:
  /// **'Filter by tag or message'**
  String get searchLog;

  /// No description provided for @minLevel.
  ///
  /// In en, this message translates to:
  /// **'Minimum level'**
  String get minLevel;

  /// No description provided for @levelVerbose.
  ///
  /// In en, this message translates to:
  /// **'Verbose'**
  String get levelVerbose;

  /// No description provided for @levelDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get levelDebug;

  /// No description provided for @levelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get levelInfo;

  /// No description provided for @levelWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get levelWarning;

  /// No description provided for @levelError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get levelError;

  /// No description provided for @levelFatal.
  ///
  /// In en, this message translates to:
  /// **'Fatal'**
  String get levelFatal;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @clearLog.
  ///
  /// In en, this message translates to:
  /// **'Clear view'**
  String get clearLog;

  /// No description provided for @logEnded.
  ///
  /// In en, this message translates to:
  /// **'The log stream ended.'**
  String get logEnded;

  /// No description provided for @logEmpty.
  ///
  /// In en, this message translates to:
  /// **'Waiting for log lines…'**
  String get logEmpty;

  /// No description provided for @logDetails.
  ///
  /// In en, this message translates to:
  /// **'Log entry'**
  String get logDetails;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navControls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get navControls;

  /// No description provided for @navPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get navPerformance;

  /// No description provided for @navBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get navBatch;

  /// No description provided for @mirrorScreen.
  ///
  /// In en, this message translates to:
  /// **'Mirror screen'**
  String get mirrorScreen;

  /// No description provided for @screenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get screenshot;

  /// No description provided for @recordScreen.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordScreen;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopRecording;

  /// No description provided for @reboot.
  ///
  /// In en, this message translates to:
  /// **'Reboot'**
  String get reboot;

  /// No description provided for @scrcpyMissing.
  ///
  /// In en, this message translates to:
  /// **'Mirroring needs scrcpy. Install it, then try again.'**
  String get scrcpyMissing;

  /// No description provided for @screenshotSaved.
  ///
  /// In en, this message translates to:
  /// **'Screenshot saved.'**
  String get screenshotSaved;

  /// No description provided for @recordingSaved.
  ///
  /// In en, this message translates to:
  /// **'Recording saved.'**
  String get recordingSaved;

  /// No description provided for @stopRecordingAt.
  ///
  /// In en, this message translates to:
  /// **'Stop recording · {time}'**
  String stopRecordingAt(String time);

  /// No description provided for @savingRecording.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingRecording;

  /// No description provided for @savingFile.
  ///
  /// In en, this message translates to:
  /// **'Saving {name}…'**
  String savingFile(String name);

  /// No description provided for @rebootBody.
  ///
  /// In en, this message translates to:
  /// **'Unsaved work in open apps is lost.'**
  String get rebootBody;

  /// No description provided for @batteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get batteryTitle;

  /// No description provided for @charging.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get charging;

  /// No description provided for @notCharging.
  ///
  /// In en, this message translates to:
  /// **'Not charging'**
  String get notCharging;

  /// No description provided for @storageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageTitle;

  /// No description provided for @ramTitle.
  ///
  /// In en, this message translates to:
  /// **'RAM'**
  String get ramTitle;

  /// No description provided for @androidTitle.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get androidTitle;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownValue;

  /// No description provided for @filesCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Install or send a file'**
  String get filesCardTitle;

  /// No description provided for @filesCardBody.
  ///
  /// In en, this message translates to:
  /// **'Files are copied to the Download folder on the device.'**
  String get filesCardBody;

  /// No description provided for @sendFile.
  ///
  /// In en, this message translates to:
  /// **'Send file'**
  String get sendFile;

  /// No description provided for @fileSent.
  ///
  /// In en, this message translates to:
  /// **'File sent.'**
  String get fileSent;

  /// No description provided for @quickShell.
  ///
  /// In en, this message translates to:
  /// **'Quick shell'**
  String get quickShell;

  /// No description provided for @shellHint.
  ///
  /// In en, this message translates to:
  /// **'Type a command, for example: getprop'**
  String get shellHint;

  /// No description provided for @runCommand.
  ///
  /// In en, this message translates to:
  /// **'Run command'**
  String get runCommand;

  /// No description provided for @shellEmpty.
  ///
  /// In en, this message translates to:
  /// **'Output appears here.'**
  String get shellEmpty;

  /// No description provided for @recentLog.
  ///
  /// In en, this message translates to:
  /// **'Recent log'**
  String get recentLog;

  /// No description provided for @openLogcat.
  ///
  /// In en, this message translates to:
  /// **'Open logcat'**
  String get openLogcat;

  /// No description provided for @screenInput.
  ///
  /// In en, this message translates to:
  /// **'Screen and input'**
  String get screenInput;

  /// No description provided for @settingDarkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get settingDarkTheme;

  /// No description provided for @settingLayoutBounds.
  ///
  /// In en, this message translates to:
  /// **'Show layout bounds'**
  String get settingLayoutBounds;

  /// No description provided for @settingShowTaps.
  ///
  /// In en, this message translates to:
  /// **'Show taps'**
  String get settingShowTaps;

  /// No description provided for @settingStayAwake.
  ///
  /// In en, this message translates to:
  /// **'Stay awake while charging'**
  String get settingStayAwake;

  /// No description provided for @settingNoAnimations.
  ///
  /// In en, this message translates to:
  /// **'Turn off animations'**
  String get settingNoAnimations;

  /// No description provided for @settingBatterySaver.
  ///
  /// In en, this message translates to:
  /// **'Battery saver'**
  String get settingBatterySaver;

  /// No description provided for @simulate.
  ///
  /// In en, this message translates to:
  /// **'Simulate'**
  String get simulate;

  /// No description provided for @resolutionLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolutionLabel;

  /// No description provided for @resolutionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use width x height, such as 1080x2400.'**
  String get resolutionInvalid;

  /// No description provided for @densityLabel.
  ///
  /// In en, this message translates to:
  /// **'Density (dpi)'**
  String get densityLabel;

  /// No description provided for @densityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 72 to 1000.'**
  String get densityInvalid;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @unplugged.
  ///
  /// In en, this message translates to:
  /// **'Unplugged'**
  String get unplugged;

  /// No description provided for @applyBattery.
  ///
  /// In en, this message translates to:
  /// **'Apply fake level'**
  String get applyBattery;

  /// No description provided for @restoreBattery.
  ///
  /// In en, this message translates to:
  /// **'Restore real battery'**
  String get restoreBattery;

  /// No description provided for @portForwarding.
  ///
  /// In en, this message translates to:
  /// **'Port forwarding'**
  String get portForwarding;

  /// No description provided for @addRule.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get addRule;

  /// No description provided for @directionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get directionLabel;

  /// No description provided for @toDevice.
  ///
  /// In en, this message translates to:
  /// **'Computer → device'**
  String get toDevice;

  /// No description provided for @toComputer.
  ///
  /// In en, this message translates to:
  /// **'Device → computer'**
  String get toComputer;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @socketHint.
  ///
  /// In en, this message translates to:
  /// **'tcp:8081'**
  String get socketHint;

  /// No description provided for @socketInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a form such as tcp:8081.'**
  String get socketInvalid;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @noRules.
  ///
  /// In en, this message translates to:
  /// **'No port rules.'**
  String get noRules;

  /// No description provided for @cpuTitle.
  ///
  /// In en, this message translates to:
  /// **'CPU'**
  String get cpuTitle;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'App memory'**
  String get memoryTitle;

  /// No description provided for @fpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Frames per second'**
  String get fpsTitle;

  /// No description provided for @noForegroundApp.
  ///
  /// In en, this message translates to:
  /// **'No app is on screen.'**
  String get noForegroundApp;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @showTable.
  ///
  /// In en, this message translates to:
  /// **'Show table'**
  String get showTable;

  /// No description provided for @showCharts.
  ///
  /// In en, this message translates to:
  /// **'Show charts'**
  String get showCharts;

  /// No description provided for @columnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get columnTime;

  /// No description provided for @topProcesses.
  ///
  /// In en, this message translates to:
  /// **'Top processes'**
  String get topProcesses;

  /// No description provided for @columnProcess.
  ///
  /// In en, this message translates to:
  /// **'Process'**
  String get columnProcess;

  /// No description provided for @columnPid.
  ///
  /// In en, this message translates to:
  /// **'PID'**
  String get columnPid;

  /// No description provided for @columnMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get columnMemory;

  /// No description provided for @chooseDevices.
  ///
  /// In en, this message translates to:
  /// **'1. Choose devices'**
  String get chooseDevices;

  /// No description provided for @chooseAction.
  ///
  /// In en, this message translates to:
  /// **'2. Choose action'**
  String get chooseAction;

  /// No description provided for @actionInstall.
  ///
  /// In en, this message translates to:
  /// **'Install APKs'**
  String get actionInstall;

  /// No description provided for @chooseApks.
  ///
  /// In en, this message translates to:
  /// **'Choose APKs'**
  String get chooseApks;

  /// No description provided for @removeApk.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeApk(String name);

  /// No description provided for @apkWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for its turn'**
  String get apkWaiting;

  /// No description provided for @apkCopying.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2: copying the APK to the device…'**
  String get apkCopying;

  /// No description provided for @apkCopyingStats.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2: copying the APK to the device · {stats}'**
  String apkCopyingStats(String stats);

  /// No description provided for @apkInstalling.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2: Android is checking and installing the app. It does not say how far it is.'**
  String get apkInstalling;

  /// No description provided for @apkTakingLong.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2: still installing. A large app can take a few minutes, but look at the device too: it may be asking you to confirm.'**
  String get apkTakingLong;

  /// No description provided for @apkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you: unlock the device and confirm the installation on its screen.'**
  String get apkConfirm;

  /// No description provided for @apkInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed. The app is ready to open on the device.'**
  String get apkInstalled;

  /// No description provided for @apkInstalledNamed.
  ///
  /// In en, this message translates to:
  /// **'{name} is installed on the device.'**
  String apkInstalledNamed(String name);

  /// No description provided for @apkNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'{name} was not installed'**
  String apkNotInstalled(String name);

  /// No description provided for @apkFailureDetail.
  ///
  /// In en, this message translates to:
  /// **'{advice} ({reason})'**
  String apkFailureDetail(String advice, String reason);

  /// No description provided for @apkDowngrade.
  ///
  /// In en, this message translates to:
  /// **'The device already has a newer version of this app. To go back to this one, uninstall the app first; that removes its data.'**
  String get apkDowngrade;

  /// No description provided for @apkDifferentSignature.
  ///
  /// In en, this message translates to:
  /// **'The device has this app from a different source, signed with another key. Uninstall that one first; that removes its data.'**
  String get apkDifferentSignature;

  /// No description provided for @apkNoSpace.
  ///
  /// In en, this message translates to:
  /// **'The device does not have enough free storage. Free some up, then try again.'**
  String get apkNoSpace;

  /// No description provided for @apkNeedsNewerAndroid.
  ///
  /// In en, this message translates to:
  /// **'This app needs a newer version of Android than the device has.'**
  String get apkNeedsNewerAndroid;

  /// No description provided for @apkMadeForOldAndroid.
  ///
  /// In en, this message translates to:
  /// **'This app was made for a version of Android that the device no longer accepts. Look for a newer version of the app.'**
  String get apkMadeForOldAndroid;

  /// No description provided for @apkWrongProcessor.
  ///
  /// In en, this message translates to:
  /// **'This APK is for a different kind of processor. Look for the one that matches the ABI on the Overview page.'**
  String get apkWrongProcessor;

  /// No description provided for @apkIncompleteApp.
  ///
  /// In en, this message translates to:
  /// **'This APK is only one part of a split app and cannot be installed alone. Look for a single, complete APK.'**
  String get apkIncompleteApp;

  /// No description provided for @apkNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'The device did not allow the installation. Accept it on the screen. Some phones also need “Install via USB” turned on in Developer options.'**
  String get apkNotAllowed;

  /// No description provided for @apkCancelled.
  ///
  /// In en, this message translates to:
  /// **'The installation was cancelled on the device. Try again and confirm it there.'**
  String get apkCancelled;

  /// No description provided for @apkBlockedByCheck.
  ///
  /// In en, this message translates to:
  /// **'The device’s app check, such as Google Play Protect, blocked this app or did not finish.'**
  String get apkBlockedByCheck;

  /// No description provided for @apkDamagedFile.
  ///
  /// In en, this message translates to:
  /// **'This file is damaged or not a valid APK. Download it again.'**
  String get apkDamagedFile;

  /// No description provided for @apkUnsigned.
  ///
  /// In en, this message translates to:
  /// **'This APK is not signed properly, and Android only installs signed apps.'**
  String get apkUnsigned;

  /// No description provided for @apkTestOnly.
  ///
  /// In en, this message translates to:
  /// **'This is a test build, which Android does not install this way. Use a release build of the app.'**
  String get apkTestOnly;

  /// No description provided for @apkConflictsWithApp.
  ///
  /// In en, this message translates to:
  /// **'Another app on the device already provides something this app defines. Uninstall that app first.'**
  String get apkConflictsWithApp;

  /// No description provided for @apkMissingFeature.
  ///
  /// In en, this message translates to:
  /// **'This app needs hardware or software that the device does not have.'**
  String get apkMissingFeature;

  /// No description provided for @apkDisconnected.
  ///
  /// In en, this message translates to:
  /// **'The connection to the device was lost. Reconnect it, then try again.'**
  String get apkDisconnected;

  /// No description provided for @apkNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'The device did not finish in time. It may still be waiting for you to confirm on its screen.'**
  String get apkNoAnswer;

  /// No description provided for @apkRefused.
  ///
  /// In en, this message translates to:
  /// **'Android refused to install this app.'**
  String get apkRefused;

  /// No description provided for @installingOfMany.
  ///
  /// In en, this message translates to:
  /// **'Installing {index} of {count} · {percent}%'**
  String installingOfMany(int index, int count, int percent);

  /// No description provided for @installedAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Installed} other{All {count} installed}}'**
  String installedAll(int count);

  /// No description provided for @installedSome.
  ///
  /// In en, this message translates to:
  /// **'{installed} installed, {failed} failed'**
  String installedSome(int installed, int failed);

  /// No description provided for @batchProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {total, plural, =1{{finished} of 1 device done} other{{finished} of {total} devices done}}'**
  String batchProgress(int percent, int finished, int total);

  /// No description provided for @commandLabel.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get commandLabel;

  /// No description provided for @savedCommands.
  ///
  /// In en, this message translates to:
  /// **'Saved commands'**
  String get savedCommands;

  /// No description provided for @newSavedCommand.
  ///
  /// In en, this message translates to:
  /// **'New saved command'**
  String get newSavedCommand;

  /// No description provided for @commandName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get commandName;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get fieldRequired;

  /// No description provided for @noSavedCommands.
  ///
  /// In en, this message translates to:
  /// **'No saved commands yet.'**
  String get noSavedCommands;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @resultRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get resultRunning;

  /// No description provided for @resultSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get resultSucceeded;

  /// No description provided for @resultFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get resultFailed;

  /// No description provided for @viewLog.
  ///
  /// In en, this message translates to:
  /// **'View log'**
  String get viewLog;

  /// No description provided for @columnResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get columnResult;

  /// No description provided for @noOutput.
  ///
  /// In en, this message translates to:
  /// **'No output.'**
  String get noOutput;

  /// No description provided for @rebootManyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reboot the selected devices?'**
  String get rebootManyTitle;

  /// No description provided for @rebootTitle.
  ///
  /// In en, this message translates to:
  /// **'Reboot {name}?'**
  String rebootTitle(String name);

  /// No description provided for @ranCommand.
  ///
  /// In en, this message translates to:
  /// **'Ran: {command}'**
  String ranCommand(String command);

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(String value);

  /// No description provided for @celsiusValue.
  ///
  /// In en, this message translates to:
  /// **'{value} °C'**
  String celsiusValue(String value);

  /// No description provided for @gigabytesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String gigabytesValue(String value);

  /// No description provided for @freeGigabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} GB free'**
  String freeGigabytes(String size);

  /// No description provided for @freeShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% free of {total} GB'**
  String freeShare(String percent, String total);

  /// No description provided for @megabytesValue.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String megabytesValue(String value);

  /// No description provided for @apiAbi.
  ///
  /// In en, this message translates to:
  /// **'API {api} · {abi}'**
  String apiAbi(String api, String abi);

  /// No description provided for @batteryLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Fake battery level: {level}%'**
  String batteryLevelLabel(int level);

  /// No description provided for @removeRuleFor.
  ///
  /// In en, this message translates to:
  /// **'Remove rule from {from}'**
  String removeRuleFor(String from);

  /// No description provided for @removeCommandFor.
  ///
  /// In en, this message translates to:
  /// **'Delete command {name}'**
  String removeCommandFor(String name);

  /// No description provided for @runCommandFor.
  ///
  /// In en, this message translates to:
  /// **'Run {name}'**
  String runCommandFor(String name);

  /// No description provided for @measuringApp.
  ///
  /// In en, this message translates to:
  /// **'Measuring {package}'**
  String measuringApp(String package);

  /// No description provided for @secondsAgo.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s ago'**
  String secondsAgo(int seconds);

  /// No description provided for @runOnDevices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Run on no devices} =1{Run on 1 device} other{Run on {count} devices}}'**
  String runOnDevices(int count);

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @adbProgram.
  ///
  /// In en, this message translates to:
  /// **'ADB program'**
  String get adbProgram;

  /// No description provided for @adbChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen by you.'**
  String get adbChosen;

  /// No description provided for @adbDetected.
  ///
  /// In en, this message translates to:
  /// **'Found automatically.'**
  String get adbDetected;

  /// No description provided for @useDetectedAdb.
  ///
  /// In en, this message translates to:
  /// **'Find automatically'**
  String get useDetectedAdb;

  /// No description provided for @author.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get author;

  /// No description provided for @portfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolio;

  /// No description provided for @donate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donate;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect, inspect and control your Android devices from your computer.'**
  String get appDescription;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licenses;

  /// No description provided for @appUpdateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for app updates'**
  String get appUpdateCheck;

  /// No description provided for @appUpdateGet.
  ///
  /// In en, this message translates to:
  /// **'Get the update'**
  String get appUpdateGet;

  /// No description provided for @appUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version.'**
  String get appUpToDate;

  /// No description provided for @appUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates. Check your connection and try again.'**
  String get appUpdateFailed;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get linkFailed;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @oledBlack.
  ///
  /// In en, this message translates to:
  /// **'OLED black'**
  String get oledBlack;

  /// No description provided for @oledBlackHelp.
  ///
  /// In en, this message translates to:
  /// **'Pure black backgrounds in the dark theme.'**
  String get oledBlackHelp;

  /// No description provided for @paletteOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get paletteOcean;

  /// No description provided for @paletteLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get paletteLavender;

  /// No description provided for @paletteRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get paletteRose;

  /// No description provided for @paletteCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get paletteCoral;

  /// No description provided for @paletteAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get paletteAmber;

  /// No description provided for @paletteTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get paletteTeal;

  /// No description provided for @appIcons.
  ///
  /// In en, this message translates to:
  /// **'App icons'**
  String get appIcons;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome! Let’s connect your first device.'**
  String get guideTitle;

  /// No description provided for @guideIntro.
  ///
  /// In en, this message translates to:
  /// **'Get the phone ready once, then connect it with a cable or over Wi-Fi.'**
  String get guideIntro;

  /// No description provided for @guideStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Settings, then About phone, and tap Build number seven times to turn on Developer options.'**
  String get guideStep1;

  /// No description provided for @guideStep2.
  ///
  /// In en, this message translates to:
  /// **'Open Developer options and turn on USB debugging.'**
  String get guideStep2;

  /// No description provided for @guideStep3.
  ///
  /// In en, this message translates to:
  /// **'Connect the phone in one of these ways:'**
  String get guideStep3;

  /// No description provided for @guideCableTitle.
  ///
  /// In en, this message translates to:
  /// **'With a cable'**
  String get guideCableTitle;

  /// No description provided for @guideCableBody.
  ///
  /// In en, this message translates to:
  /// **'Plug the phone in and tap Allow when it asks to trust this computer.'**
  String get guideCableBody;

  /// No description provided for @guideWirelessTitle.
  ///
  /// In en, this message translates to:
  /// **'Over Wi-Fi (Android 11 and newer)'**
  String get guideWirelessTitle;

  /// No description provided for @guideWirelessBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on Wireless debugging in Developer options, keep the phone and this computer on the same network, then choose Pair device.'**
  String get guideWirelessBody;

  /// No description provided for @guideOlderNote.
  ///
  /// In en, this message translates to:
  /// **'On Android 10 and older, plug in first, then choose Go wireless on the Devices page.'**
  String get guideOlderNote;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get guideDone;

  /// No description provided for @settingsGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get settingsGuideTitle;

  /// No description provided for @settingsGuideBody.
  ///
  /// In en, this message translates to:
  /// **'Shown the first time the app opens: how to get a phone ready and connected.'**
  String get settingsGuideBody;

  /// No description provided for @showGuide.
  ///
  /// In en, this message translates to:
  /// **'Show the guide'**
  String get showGuide;

  /// No description provided for @iconCacheHelp.
  ///
  /// In en, this message translates to:
  /// **'Icons are copied from devices and kept on this computer, so that they load quickly.'**
  String get iconCacheHelp;

  /// No description provided for @clearIconCache.
  ///
  /// In en, this message translates to:
  /// **'Clear icon cache'**
  String get clearIconCache;

  /// No description provided for @iconCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Icon cache cleared.'**
  String get iconCacheCleared;

  /// No description provided for @iconCacheFailed.
  ///
  /// In en, this message translates to:
  /// **'The icon cache could not be cleared.'**
  String get iconCacheFailed;

  /// No description provided for @toolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsTitle;

  /// No description provided for @toolsIntro.
  ///
  /// In en, this message translates to:
  /// **'Android Debugging Bridge (ADB) is needed to communicate with your Android device. Scrcpy is needed to allow screen mirroring to work. Download them here.'**
  String get toolsIntro;

  /// No description provided for @toolAdbName.
  ///
  /// In en, this message translates to:
  /// **'adb'**
  String get toolAdbName;

  /// No description provided for @toolAdbRole.
  ///
  /// In en, this message translates to:
  /// **'Talks to your phone'**
  String get toolAdbRole;

  /// No description provided for @toolScrcpyName.
  ///
  /// In en, this message translates to:
  /// **'scrcpy'**
  String get toolScrcpyName;

  /// No description provided for @toolScrcpyRole.
  ///
  /// In en, this message translates to:
  /// **'Shows and controls the phone’s screen'**
  String get toolScrcpyRole;

  /// No description provided for @toolVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String toolVersion(String version);

  /// No description provided for @toolNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet'**
  String get toolNotDownloaded;

  /// No description provided for @toolUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get toolUpToDate;

  /// No description provided for @toolUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String toolUpdateAvailable(String version);

  /// No description provided for @toolUnsupported.
  ///
  /// In en, this message translates to:
  /// **'No download is offered for this computer.'**
  String get toolUnsupported;

  /// No description provided for @toolChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get toolChecking;

  /// No description provided for @toolDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get toolDownloading;

  /// No description provided for @toolDownloadingStats.
  ///
  /// In en, this message translates to:
  /// **'Downloading · {stats}'**
  String toolDownloadingStats(String stats);

  /// No description provided for @toolInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get toolInstalling;

  /// No description provided for @toolDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get toolDownload;

  /// No description provided for @toolUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get toolUpdate;

  /// No description provided for @toolsCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get toolsCheck;

  /// No description provided for @toolsDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all'**
  String get toolsDownloadAll;

  /// No description provided for @toolsUpdateAll.
  ///
  /// In en, this message translates to:
  /// **'Update all'**
  String get toolsUpdateAll;

  /// No description provided for @toolsSources.
  ///
  /// In en, this message translates to:
  /// **'Downloads Android Debugging Bridge (ADB) and Scrcpy from Google and GitHub respectively. '**
  String get toolsSources;

  /// No description provided for @toolsFolder.
  ///
  /// In en, this message translates to:
  /// **'Saved in {folder}'**
  String toolsFolder(String folder);

  /// No description provided for @toolFailureNetwork.
  ///
  /// In en, this message translates to:
  /// **'The download site could not be reached. Check your connection and try again.'**
  String get toolFailureNetwork;

  /// No description provided for @toolFailureNoChecksum.
  ///
  /// In en, this message translates to:
  /// **'No checksum is published for this version, so it was not downloaded.'**
  String get toolFailureNoChecksum;

  /// No description provided for @toolFailureChecksumMismatch.
  ///
  /// In en, this message translates to:
  /// **'The download did not match its checksum and was deleted.'**
  String get toolFailureChecksumMismatch;

  /// No description provided for @toolFailureDamagedArchive.
  ///
  /// In en, this message translates to:
  /// **'The download could not be unpacked.'**
  String get toolFailureDamagedArchive;

  /// No description provided for @toolFailureStorage.
  ///
  /// In en, this message translates to:
  /// **'The tool could not be saved on this computer.'**
  String get toolFailureStorage;

  /// No description provided for @adbDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded by this app.'**
  String get adbDownloaded;

  /// No description provided for @guideComputerHeading.
  ///
  /// In en, this message translates to:
  /// **'On this computer'**
  String get guideComputerHeading;

  /// No description provided for @guidePhoneHeading.
  ///
  /// In en, this message translates to:
  /// **'On the phone'**
  String get guidePhoneHeading;

  /// No description provided for @guideToolsBody.
  ///
  /// In en, this message translates to:
  /// **'The app needs adb to talk to phones, and scrcpy to show their screens. Download them now, or skip this to use the ones already installed.'**
  String get guideToolsBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
