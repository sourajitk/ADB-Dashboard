import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../shared/l10n.dart';
import 'home_shell.dart';
import 'services.dart';
import 'theme.dart';

class AdbDashboardApp extends StatelessWidget {
  const AdbDashboardApp({super.key, required this.services});

  final AppServices services;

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
