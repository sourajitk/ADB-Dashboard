import 'package:material_ui/material_ui.dart';

import '../../../../app/dimensions.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../../../shared/section_card.dart';
import '../overview_controller.dart';

/// Runs one shell command at a time and keeps the output.
class QuickShell extends StatefulWidget {
  const QuickShell({super.key, required this.overview});

  final OverviewController overview;

  @override
  State<QuickShell> createState() => _QuickShellState();
}

class _QuickShellState extends State<QuickShell> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final command = _input.text.trim();
    if (command.isEmpty || widget.overview.isBusy) {
      return;
    }
    _input.clear();
    await report(context, widget.overview.runCommand(command));
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.quickShell,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Output(overview: widget.overview),
        TextField(
          controller: _input,
          style: monospace.copyWith(fontSize: 13),
          decoration: InputDecoration(
            hintText: context.l10n.shellHint,
            suffixIcon: IconButton(
              tooltip: context.l10n.runCommand,
              icon: const Icon(Icons.play_arrow),
              onPressed: _run,
            ),
          ),
          onSubmitted: (_) => _run(),
        ),
      ],
    ),
  );
}

/// Takes no more room than its text needs, up to a limit.
class _Output extends StatelessWidget {
  const _Output({required this.overview});

  static const double _maxHeight = 240;

  final OverviewController overview;

  @override
  Widget build(BuildContext context) {
    if (overview.history.isEmpty) {
      return Text(context.l10n.shellEmpty);
    }
    final text = [
      for (final entry in overview.history)
        '\$ ${entry.command}\n${entry.output}',
    ].join('\n');
    return Container(
      constraints: const BoxConstraints(maxHeight: _maxHeight),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: appRadius,
      ),
      // Reversed so that the newest output stays in view.
      child: SingleChildScrollView(
        reverse: true,
        child: SizedBox(
          width: double.infinity,
          child: SelectableText(text, style: monospace),
        ),
      ),
    );
  }
}
