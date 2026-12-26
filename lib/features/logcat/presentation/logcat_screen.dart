import 'package:material_ui/material_ui.dart';

import '../../../app/dimensions.dart';
import '../../../app/services.dart';
import '../../../shared/l10n.dart';
import '../../../shared/page_layout.dart';
import '../../../shared/search_field.dart';
import '../domain/log_entry.dart';
import 'log_list.dart';
import 'logcat_controller.dart';

class LogcatScreen extends StatefulWidget {
  const LogcatScreen({
    super.key,
    required this.serial,
    required this.services,
    required this.picker,
    required this.switcher,
  });

  final String serial;
  final AppServices services;
  final Widget picker;
  final Widget switcher;

  @override
  State<LogcatScreen> createState() => _LogcatScreenState();
}

class _LogcatScreenState extends State<LogcatScreen> {
  late final LogcatController _log;

  @override
  void initState() {
    super.initState();
    _log = LogcatController(widget.services.adb, widget.serial)..start();
  }

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _log,
    builder: (context, _) {
      final l10n = context.l10n;
      return Column(
        spacing: AppDimensions.pageGap,
        children: [
          PageHeader(
            picker: widget.picker,
            switcher: widget.switcher,
            actions: [
              HeaderButton(
                child: FilledButton.tonalIcon(
                  onPressed: () => _log.setPaused(value: !_log.isPaused),
                  icon: Icon(_log.isPaused ? Icons.play_arrow : Icons.pause),
                  label: Text(_log.isPaused ? l10n.resume : l10n.pause),
                ),
              ),
              HeaderButton(
                child: OutlinedButton.icon(
                  onPressed: _log.clear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: Text(l10n.clearLog),
                ),
              ),
            ],
          ),
          _LogFilters(log: _log),
          if (_log.hasEnded || _log.error != null) _buildEnded(),
          Expanded(
            child: _log.entries.isEmpty
                ? Center(child: Text(l10n.logEmpty))
                : LogList(entries: _log.entries),
          ),
        ],
      );
    },
  );

  Widget _buildEnded() {
    final l10n = context.l10n;
    final error = _log.error;
    return MaterialBanner(
      content: Text(error == null ? l10n.logEnded : describeError(l10n, error)),
      actions: [TextButton(onPressed: _log.start, child: Text(l10n.retry))],
    );
  }
}

class _LogFilters extends StatelessWidget {
  const _LogFilters({required this.log});

  final LogcatController log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(LogLevel level) => switch (level) {
      LogLevel.verbose => l10n.levelVerbose,
      LogLevel.debug => l10n.levelDebug,
      LogLevel.info => l10n.levelInfo,
      LogLevel.warning => l10n.levelWarning,
      LogLevel.error => l10n.levelError,
      LogLevel.fatal => l10n.levelFatal,
    };
    return Row(
      spacing: 12,
      children: [
        DropdownMenu<LogLevel>(
          label: Text(l10n.minLevel),
          initialSelection: log.minLevel,
          requestFocusOnTap: false,
          onSelected: (level) => log.setMinLevel(level ?? LogLevel.verbose),
          dropdownMenuEntries: [
            for (final level in LogLevel.values)
              DropdownMenuEntry(value: level, label: label(level)),
          ],
        ),
        Expanded(
          child: SearchField(hint: l10n.searchLog, onChanged: log.search),
        ),
      ],
    );
  }
}
