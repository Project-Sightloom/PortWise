import '../../../core/time/zone_offset.dart';

/// A port the user can choose. Only its name, country, time zone and rough
/// position are built in; nothing here says whether it is open or how to get in.
class Port {
  const Port(
    this.code,
    this.name,
    this.country,
    this.zone,
    this.latitude,
    this.longitude,
  );

  /// UN/LOCODE.
  final String code;
  final String name;
  final String country;

  /// IANA time zone.
  final String zone;

  /// To about a kilometre. Not for navigation.
  final double latitude;
  final double longitude;

  Duration? offsetAt(DateTime instant) => zoneOffset(zone, instant);

  /// Whether every word of [text] is in the name, country or code.
  bool matches(String text) => text
      .toLowerCase()
      .split(' ')
      .every('$name $country $code'.toLowerCase().contains);
}
