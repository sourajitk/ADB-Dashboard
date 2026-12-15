import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/l10n.dart';
import 'link_opener.dart';

/// Who made the app, with their portfolio to open or copy.
class AuthorCard extends StatelessWidget {
  const AuthorCard({
    super.key,
    required this.name,
    required this.url,
    required this.picture,
    required this.links,
  });

  final String name;
  final Uri url;

  /// Loaded from the network; the initials show until it arrives, and stay
  /// if it cannot be loaded.
  final Uri picture;
  final LinkOpener links;

  static const double _avatarRadius = 28;

  /// The address without its scheme, which adds nothing for a reader.
  String get _address => '${url.host}${url.path}';

  String get _initials => [
    for (final word in name.split(' ').where((word) => word.isNotEmpty).take(2))
      word.characters.first.toUpperCase(),
  ].join();

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.linkFailed;
    if (!await links.open(url) && messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.linkCopied;
    await Clipboard.setData(ClipboardData(text: url.toString()));
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => Card.filled(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        spacing: 16,
        children: [
          _buildAvatar(context),
          Expanded(child: _buildIdentity(context)),
          IconButton(
            tooltip: context.l10n.copyLink,
            icon: const Icon(Icons.copy),
            onPressed: () => _copy(context),
          ),
          FilledButton.tonalIcon(
            onPressed: () => _open(context),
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
        Text(_address, style: muted),
      ],
    );
  }
}
