import 'package:material_ui/material_ui.dart';

import '../../../../shared/l10n.dart';

/// Looks for devices again now, without waiting for the next poll. It spins
/// while it works, because an unchanged list gives no other sign.
class RefreshButton extends StatefulWidget {
  const RefreshButton({super.key, required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  State<RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<RefreshButton> {
  static const double _spinnerSize = 18;

  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: context.l10n.refresh,
    onPressed: _isRefreshing ? null : _refresh,
    icon: _isRefreshing
        ? const SizedBox.square(
            dimension: _spinnerSize,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.refresh),
  );
}
