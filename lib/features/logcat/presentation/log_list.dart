import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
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
    final scaler = MediaQuery.textScalerOf(context);
    return NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: ListView.builder(
        controller: _scroll,
        itemExtent: scaler.scale(22),
        itemCount: widget.entries.length,
        itemBuilder: (context, index) =>
            _LogLine(widget.entries[index], scaler: scaler),
      ),
    );
  }
}

/// One line in columns: time, level, tag and message.
class _LogLine extends StatelessWidget {
  const _LogLine(this.entry, {required this.scaler});

  static const double _timeWidth = 136;
  static const double _tagWidth = 168;

  final LogEntry entry;
  final TextScaler scaler;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isError = entry.level.index >= LogLevel.error.index;
    Text text(String value, Color color) => Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: monospace.copyWith(color: color),
    );
    final message = text(
      entry.message,
      isError ? colors.error : colors.onSurface,
    );
    return MergeSemantics(
      child: InkWell(
        onTap: () => showMessage(
          context,
          title: context.l10n.logDetails,
          body: _describe(),
        ),
        child: entry.time.isEmpty
            ? Align(alignment: Alignment.centerLeft, child: message)
            : Row(
                spacing: 8,
                children: [
                  SizedBox(
                    width: scaler.scale(_timeWidth),
                    child: text(entry.time, colors.onSurfaceVariant),
                  ),
                  _LevelBadge(level: entry.level, size: scaler.scale(16)),
                  SizedBox(
                    width: scaler.scale(_tagWidth),
                    child: text(entry.tag, colors.primary),
                  ),
                  Expanded(child: message),
                ],
              ),
      ),
    );
  }

  /// The whole line, for the dialog that shows what did not fit.
  String _describe() => entry.time.isEmpty
      ? entry.message
      : '${entry.time}  ${entry.level.letter}  ${entry.tag}: '
            '${entry.message}';
}

/// The letter of a level, on a color that tells the serious ones apart.
class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level, required this.size});

  final LogLevel level;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = theme.extension<StatusColors>()!;
    final (background, foreground) = switch (level) {
      LogLevel.verbose || LogLevel.debug => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      LogLevel.info => (status.info, status.onInfo),
      LogLevel.warning => (status.warning, status.onWarning),
      LogLevel.error || LogLevel.fatal => (colors.error, colors.onError),
    };
    return Container(
      width: size + 4,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        level.letter,
        style: monospace.copyWith(
          color: foreground,
          fontSize: 11,
          height: 1,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
