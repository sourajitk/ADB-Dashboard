import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';
import '../../../../shared/section_card.dart';
import '../../../apps/data/icon_repository.dart';

/// Explains the icon cache and lets the user empty it.
class IconCacheCard extends StatelessWidget {
  const IconCacheCard({super.key, required this.icons});

  final AppIconRepository icons;

  Future<void> _clear(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    var message = l10n.iconCacheCleared;
    try {
      await icons.clear();
    } on FileSystemException {
      message = l10n.iconCacheFailed;
    }
    if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.appIcons,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(context.l10n.iconCacheHelp),
        OutlinedButton.icon(
          onPressed: () => _clear(context),
          icon: const Icon(Icons.delete_sweep_outlined),
          label: Text(context.l10n.clearIconCache),
        ),
      ],
    ),
  );
}
