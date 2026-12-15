import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';

/// Brings back the guide to connecting a phone, which is shown once.
class GuideCard extends StatelessWidget {
  const GuideCard({super.key, required this.onShow});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.settingsGuideTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(context.l10n.settingsGuideBody),
        OutlinedButton.icon(
          onPressed: onShow,
          icon: const Icon(Icons.help_outline),
          label: Text(context.l10n.showGuide),
        ),
      ],
    ),
  );
}
