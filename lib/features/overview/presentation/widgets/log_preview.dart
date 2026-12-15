import 'package:material_ui/material_ui.dart';

import '../../../../core/adb/adb_client.dart';
import '../../../../shared/l10n.dart';
import '../../../../shared/monospace.dart';
import '../../../../shared/section_card.dart';
import '../../../logcat/domain/log_entry.dart';
import '../../../logcat/presentation/logcat_controller.dart';

/// The last few log lines, with a way to the full log.
class LogPreview extends StatefulWidget {
  const LogPreview({
    super.key,
    required this.serial,
    required this.adb,
    required this.onOpen,
  });

  final String serial;
  final AdbClient adb;
  final VoidCallback onOpen;

  @override
  State<LogPreview> createState() => _LogPreviewState();
}

class _LogPreviewState extends State<LogPreview> {
  static const int _lines = 5;

  late final LogcatController _log;

  @override
  void initState() {
    super.initState();
    _log = LogcatController(
      widget.adb,
      widget.serial,
      capacity: _lines,
      batchInterval: const Duration(seconds: 1),
    )..start();
  }

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  String _describe(LogEntry entry) => entry.time.isEmpty
      ? entry.message
      : '${entry.level.letter}  ${entry.tag}: ${entry.message}';

  @override
  Widget build(BuildContext context) => SectionCard(
    title: context.l10n.recentLog,
    trailing: TextButton(
      onPressed: widget.onOpen,
      child: Text(context.l10n.openLogcat),
    ),
    child: ListenableBuilder(
      listenable: _log,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_log.entries.isEmpty) Text(context.l10n.logEmpty),
          for (final entry in _log.entries)
            Text(
              _describe(entry),
              style: monospace,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    ),
  );
}
