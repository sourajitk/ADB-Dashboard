final RegExp _host = RegExp(r'^[A-Za-z0-9.-]+$');
final RegExp _code = RegExp(r'^\d{6}$');

bool isValidHost(String value) => _host.hasMatch(value);

bool isValidPort(String value) {
  final port = int.tryParse(value);
  return port != null && port > 0 && port <= 65535;
}

bool isValidPairingCode(String value) => _code.hasMatch(value);

/// Turns `host` or `host:port` into a connect address, or null if invalid.
String? normalizeAddress(String input) {
  final parts = input.trim().split(':');
  if (parts.length > 2 || !isValidHost(parts.first)) {
    return null;
  }
  final port = parts.length == 2 ? parts[1] : '5555';
  return isValidPort(port) ? '${parts.first}:$port' : null;
}
