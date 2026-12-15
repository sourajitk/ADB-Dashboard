import 'package:material_ui/material_ui.dart';

import '../../shared/l10n.dart';
import 'link_opener.dart';
import 'open_link.dart';

/// Who made the app, with buttons for their portfolio and to donate.
class AuthorCard extends StatelessWidget {
  const AuthorCard({
    super.key,
    required this.name,
    required this.url,
    required this.donateUrl,
    required this.picture,
    required this.links,
  });

  final String name;
  final Uri url;
  final Uri donateUrl;

  /// Loaded from the network; the initials show until it arrives, and stay
  /// if it cannot be loaded.
  final Uri picture;
  final LinkOpener links;

  static const double _avatarRadius = 28;

  String get _initials => [
    for (final word in name.split(' ').where((word) => word.isNotEmpty).take(2))
      word.characters.first.toUpperCase(),
  ].join();

  @override
  Widget build(BuildContext context) => Card.filled(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        spacing: 16,
        children: [
          _buildAvatar(context),
          Expanded(child: _buildIdentity(context)),
          OutlinedButton.icon(
            onPressed: () => openLink(context, links, donateUrl),
            icon: const Icon(Icons.favorite_border),
            label: Text(context.l10n.donate),
          ),
          FilledButton.tonalIcon(
            onPressed: () => openLink(context, links, url),
            icon: const Icon(Icons.open_in_new),
            label: Text(context.l10n.portfolio),
          ),
        ],
      ),
    ),
  );

  /// The picture is decorative: the name beside it says who this is.
  Widget _buildAvatar(BuildContext context) {
    final theme = Theme.of(context);
    final pixels = 2 * _avatarRadius * MediaQuery.devicePixelRatioOf(context);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: _avatarRadius,
        foregroundImage: ResizeImage(
          NetworkImage(picture.toString()),
          width: pixels.round(),
        ),
        // Offline or a failed request leaves the initials showing.
        onForegroundImageError: (_, _) {},
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        child: Text(
          _initials,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }

  Widget _buildIdentity(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(context.l10n.author, style: muted),
        Text(name, style: theme.textTheme.titleLarge),
      ],
    );
  }
}
