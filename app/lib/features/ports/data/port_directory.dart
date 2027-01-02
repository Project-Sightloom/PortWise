import '../domain/port.dart';

part 'world_ports.g.dart';

final portsByCode = {for (final port in portDirectory) port.code: port};
final _searchIndex = [
  for (final port in portDirectory) (port, port.searchText),
];
final _codeQuery = RegExp(r'^[a-z]{2}\s?[a-z0-9]{3}$');
final _wpiQuery = RegExp(r'^(?:wpi[- ]?)?(\d+)$');

/// Scan the normalized text once per keystroke, including when SOS needs
/// countries for matching ports. Never scan the directory once per country.
Iterable<Port> searchPorts(String text) {
  final value = text.trim().toLowerCase();
  if (value.isEmpty) return portDirectory;
  // Keep all terminals that share a code. For instance ISSEY should not
  // also return Mevagissey merely because its name contains those letters.
  if (_codeQuery.hasMatch(value)) {
    final code = value.replaceAll(RegExp(r'\s'), '').toUpperCase();
    final exact = portDirectory
        .where((p) => p.locode == code || p.code == code)
        .toList();
    if (exact.isNotEmpty) return exact;
  }
  final number = _wpiQuery.firstMatch(value)?.group(1);
  if (number != null) {
    final id = int.tryParse(number);
    if (id == null) return const [];
    final exact = portDirectory.where((p) => p.wpiNumber == id).toList();
    if (exact.isNotEmpty) return exact;
  }
  final words = value.split(RegExp(r'\s+'));
  return _searchIndex
      .where((row) => words.every(row.$2.contains))
      .map((row) => row.$1);
}
