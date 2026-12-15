import '../l10n/app_localizations.dart';

const int _step = 1024;

/// A size in the largest unit it fills, with one decimal while it is small:
/// "1.2 MB", "38 MB".
String formatBytes(AppLocalizations l10n, int bytes) {
  if (bytes < _step) {
    return l10n.bytesValue('$bytes');
  }
  var value = bytes / _step;
  var unit = l10n.kilobytesValue;
  for (final larger in [l10n.megabytesValue, l10n.gigabytesValue]) {
    if (value < _step) {
      break;
    }
    value /= _step;
    unit = larger;
  }
  return unit(value.toStringAsFixed(value < 10 ? 1 : 0));
}
