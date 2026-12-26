/// Bytes copied so far, and how fast.
final class CopyStats {
  const CopyStats({
    required this.copied,
    this.total,
    this.bytesPerSecond,
    this.isEstimate = false,
  });

  final int copied;

  /// Null when the size of the source could not be read.
  final int? total;

  /// Null until there is something to compare with.
  final double? bytesPerSecond;

  /// True when [total] is a guess, so that only the share and the speed are
  /// worth showing.
  final bool isEstimate;

  /// From 0 to 1, or null when [total] does not allow it.
  double? get fraction => switch (total) {
    null || 0 => null,
    final total => (copied / total).clamp(0, 1),
  };
}

typedef CopyListener = void Function(CopyStats stats);

/// A copy that is running: file [index] of [count].
final class Transfer {
  const Transfer(this.name, {this.index = 1, this.count = 1, this.stats});

  final String name;
  final int index;
  final int count;
  final CopyStats? stats;

  Transfer withStats(CopyStats stats) =>
      Transfer(name, index: index, count: count, stats: stats);
}
