import 'package:material_ui/material_ui.dart';

import '../../app/dimensions.dart';
import '../../shared/l10n.dart';
import '../../shared/section_card.dart';
import 'about_info.dart';
import 'author_card.dart';
import 'link_opener.dart';
import 'open_link.dart';

/// What the app is, who made it and where to find more.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.links});

  final LinkOpener links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.pageGap,
      children: [
        _buildApp(context),
        AuthorCard(
          name: AboutInfo.author,
          url: AboutInfo.portfolio,
          donateUrl: AboutInfo.donate,
          picture: AboutInfo.picture,
          links: links,
        ),
      ],
    );
  }

  Widget _buildApp(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.appTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(l10n.appVersion(AboutInfo.version)),
          Text(l10n.appDescription),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => openLink(context, links, AboutInfo.source),
                icon: const Icon(Icons.code),
                label: Text(l10n.sourceCode),
              ),
              OutlinedButton(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appTitle,
                  applicationVersion: AboutInfo.version,
                ),
                child: Text(l10n.licenses),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
