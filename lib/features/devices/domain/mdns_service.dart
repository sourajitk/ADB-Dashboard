/// A wireless-debugging service advertised on the local network.
final class MdnsService {
  const MdnsService({
    required this.name,
    required this.type,
    required this.address,
  });

  final String name;

  /// For example `_adb-tls-connect._tcp`.
  final String type;

  /// `host:port`.
  final String address;

  String get host => address.substring(0, address.lastIndexOf(':'));

  bool get isConnect => type.startsWith('_adb-tls-connect');

  bool get isPairing => type.startsWith('_adb-tls-pairing');

  @override
  bool operator ==(Object other) =>
      other is MdnsService &&
      other.name == name &&
      other.type == type &&
      other.address == address;

  @override
  int get hashCode => Object.hash(name, type, address);
}
