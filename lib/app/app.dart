import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../shared/l10n.dart';
import 'home_shell.dart';
import 'services.dart';
import 'theme.dart';

class AdbDashboardApp extends StatefulWidget {
  const AdbDashboardApp({super.key, required this.services});

  final AppServices services;

  @override
  State<AdbDashboardApp> createState() => _AdbDashboardAppState();
}

class _AdbDashboardAppState extends State<AdbDashboardApp> {
  late final AppLifecycleListener _lifecycle;

  AppServices get services => widget.services;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onExitRequested: _closeAdb);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// adb's server is a separate program that would outlive the app.
  Future<AppExitResponse> _closeAdb() async {
    await services.adb.close();
    return AppExitResponse.exit;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: services.settings,
    builder: (context, _) => MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: buildTheme(Brightness.light, palette: services.settings.palette),
      darkTheme: buildTheme(
        Brightness.dark,
        palette: services.settings.palette,
        isOled: services.settings.isOled,
      ),
      themeMode: services.settings.themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomeShell(services: services),
    ),
  );
}
