import '../../explore/domain/place.dart';

/// The facts about a place that a trip needs, copied so it works offline.
class TripStop {
  const TripStop({
    required this.id,
    required this.name,
    this.latitude,
    this.longitude,
    this.opensAt,
    this.closesAt,
    this.utcOffset,
    this.visitMinutes,
    this.priceUsd,
    this.pickup,
    this.sample = false,
  });

  factory TripStop.fromPlace(Place place) => TripStop(
    id: place.id,
    name: place.name,
    latitude: place.latitude,
    longitude: place.longitude,
    opensAt: place.opensAt,
    closesAt: place.closesAt,
    utcOffset: place.utcOffset,
    visitMinutes: place.visitMinutes,
    priceUsd: place.priceUsd,
    pickup: place.pickup,
    sample: place.sample,
  );

  factory TripStop.fromJson(Map<String, Object?> json) => TripStop(
    id: json['id']! as String,
    name: json['name']! as String,
    latitude: (json['lat'] as num?)?.toDouble(),
    longitude: (json['lng'] as num?)?.toDouble(),
    opensAt: json['opens'] as int?,
    closesAt: json['closes'] as int?,
    utcOffset: switch (json['offset']) {
      final int minutes => Duration(minutes: minutes),
      _ => null,
    },
    visitMinutes: json['visit'] as int?,
    priceUsd: json['price'] as int?,
    pickup: json['pickup'] as String?,
    sample: json['sample'] == true,
  );

  final String id;
  final String name;
  final double? latitude;
  final double? longitude;
  final int? opensAt;
  final int? closesAt;
  final Duration? utcOffset;
  final int? visitMinutes;
  final int? priceUsd;
  final String? pickup;
  final bool sample;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'lat': latitude,
    'lng': longitude,
    'opens': opensAt,
    'closes': closesAt,
    'offset': utcOffset?.inMinutes,
    'visit': visitMinutes,
    'price': priceUsd,
    'pickup': pickup,
    'sample': sample,
  };
}
