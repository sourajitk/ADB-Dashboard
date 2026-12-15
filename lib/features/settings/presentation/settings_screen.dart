import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../about/about_section.dart';
import 'widgets/adb_card.dart';
import 'widgets/appearance_card.dart';
import 'widgets/icon_cache_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: services.settings,
    builder: (context, _) => Column(
      spacing: AppDimensions.pageGap,
      children: [
        PageHeader(title: context.l10n.navSettings),
        Expanded(
          child: ListView(
            children: [
              AppearanceCard(settings: services.settings),
              const SizedBox(height: AppDimensions.pageGap),
              AdbCard(
                // Asks the new program for its version after a change.
                key: ValueKey(services.settings.adbPath),
                services: services,
              ),
              const SizedBox(height: AppDimensions.pageGap),
              IconCacheCard(icons: services.icons),
              const SizedBox(height: AppDimensions.pageGap),
              AboutSection(links: services.links),
            ],
          ),
        ),
      ],
    ),
  );
}
