import '../../../core/time/zone_offset.dart';

/// Order agrees with FLAGS in tool/import_wpi.py. Unknown is not a refusal.
enum PortService {
  medical,
  water,
  provisions,
  airport,
  rail,
  radio,
  garbage,
  electricity,
  fuel,
  diesel,
  pilot,
  tugs,
}

class Port {
  const Port(
    this.code,
    this.name,
    this.country,
    this.zone,
    this.latitude,
    this.longitude,
    this.countryCode,
    this.wpiNumber,
    this.locode,
    this.sourceName,
    this.aliases,
    this.waterBody,
    this.harbourType,
    this.harbourSize,
    this._availability,
  );

  /// Persistent key for Home, trips and saved places. WPI and UN identifiers
  /// can both be missing or shared by two different terminals.
  final String code;
  final String name;
  final String country;
  final String? zone;
  final double latitude;
  final double longitude;
  final String countryCode;
  final int? wpiNumber;
  final String? locode;
  final String sourceName;
  final String aliases;
  final String waterBody;
  final String harbourType;
  final String harbourSize;
  final String _availability;

  String get identifier => locode ?? 'WPI $wpiNumber';
  String get reference =>
      [country, ?locode, if (wpiNumber != null) 'WPI $wpiNumber'].join(' · ');

  bool? offers(PortService service) => switch (_availability[service.index]) {
    'Y' => true,
    'N' => false,
    _ => null,
  };

  Duration? offsetAt(DateTime instant) => switch (zone) {
    final value? => zoneOffset(value, instant),
    null => null,
  };

  String get searchText =>
      '$name $country $countryCode $code ${locode ?? ''} $sourceName $aliases WPI${wpiNumber ?? ''}'
          .toLowerCase();
}
