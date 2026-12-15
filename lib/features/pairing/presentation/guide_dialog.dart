import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n.dart';
import '../../tools/presentation/tools_controller.dart';
import '../../tools/presentation/widgets/tools_panel.dart';

/// Explains how to get a phone ready and connected. Resolves to true when the
/// user chooses to pair a device now.
Future<bool> showPairingGuide(
  BuildContext context,
  ToolsController tools,
) async {
  final pair = await showDialog<bool>(
    context: context,
    builder: (context) => _GuideDialog(tools: tools),
  );
  return pair ?? false;
}

class _GuideDialog extends StatelessWidget {
  const _GuideDialog({required this.tools});

  final ToolsController tools;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.guideTitle, textAlign: TextAlign.center),
      scrollable: true,
      // The scrolling content is cut off where the buttons start, so they
      // need room above them.
      actionsPadding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      content: SizedBox(
        width: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            Text(l10n.guideIntro),
            Text(
              l10n.guideComputerHeading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ToolsPanel(tools: tools, intro: l10n.guideToolsBody),
            Text(
              l10n.guidePhoneHeading,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            _Step(number: 1, text: l10n.guideStep1),
            _Step(number: 2, text: l10n.guideStep2),
            _Step(number: 3, text: l10n.guideStep3),
            _Way(
              icon: Icons.usb,
              title: l10n.guideCableTitle,
              body: l10n.guideCableBody,
            ),
            _Way(
              icon: Icons.wifi,
              title: l10n.guideWirelessTitle,
              body: l10n.guideWirelessBody,
            ),
            Text(
              l10n.guideOlderNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.guideDone),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.pairDevice),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          child: Text('$number'),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(text),
          ),
        ),
      ],
    );
  }
}

/// One way of connecting, set apart from the numbered steps.
class _Way extends StatelessWidget {
  const _Way({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
