import 'package:material_ui/material_ui.dart';

import '../../../shared/dialogs.dart';
import '../../../shared/l10n.dart';
import '../../../shared/monospace.dart';
import '../domain/log_entry.dart';

/// A lazily built log that stays at the newest line until the user scrolls
/// up.
class LogList extends StatefulWidget {
  const LogList({super.key, required this.entries});

  final List<LogEntry> entries;

  @override
  State<LogList> createState() => _LogListState();
}

class _LogListState extends State<LogList> {
  final _scroll = ScrollController();
  bool _isFollowing = true;

  @override
  void initState() {
    super.initState();
    _followAfterFrame();
  }

  @override
  void didUpdateWidget(LogList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _followAfterFrame();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _followAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isFollowing && _scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  bool _onScrollEnd(ScrollEndNotification notification) {
    final metrics = notification.metrics;
    _isFollowing = metrics.pixels >= metrics.maxScrollExtent - 24;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final extent = MediaQuery.textScalerOf(context).scale(20);
    return NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: ListView.builder(
        controller: _scroll,
        itemExtent: extent,
        itemCount: widget.entries.length,
        itemBuilder: (context, index) => _LogLine(widget.entries[index]),
      ),
    );
  }
}

class _LogLine extends StatelessWidget {
  const _LogLine(this.entry);

  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isError = entry.level.index >= LogLevel.error.index;
    final text = entry.time.isEmpty
        ? entry.message
        : '${entry.time}  ${entry.level.letter}  ${entry.tag}: '
              '${entry.message}';
    return InkWell(
      onTap: () =>
          showMessage(context, title: context.l10n.logDetails, body: text),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: monospace.copyWith(
          color: isError ? colors.error : colors.onSurface,
          fontWeight: entry.level == LogLevel.warning ? FontWeight.bold : null,
        ),
      ),
    );
  }
}
