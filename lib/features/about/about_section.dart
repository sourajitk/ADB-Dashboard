import 'package:material_ui/material_ui.dart';

import '../../app/dimensions.dart';
import 'about_info.dart';
import 'app_card.dart';
import 'app_updates.dart';
import 'author_card.dart';
import 'link_opener.dart';

/// What the app is, who made it and where to find more.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.links, required this.updates});

  final LinkOpener links;
  final AppUpdates updates;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.pageGap,
      children: [
        AppCard(links: links, updates: updates),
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
}
