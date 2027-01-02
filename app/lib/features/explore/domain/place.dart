import 'place_review.dart';

enum PlaceCategory {
  attraction,
  locality,
  food,
  shopping,
  transport,
  connectivity,
  money,
  medical,
  welfare,
  facility,
  entertainment,
  nature,
}

enum TravelMode { walk, taxi, transit }

/// One place, from whatever source supplies it. A null field means unknown.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    this.city,
    this.priceUsd,
    this.localPrice,
    this.distanceKm,
    this.latitude,
    this.longitude,
    this.opensAt,
    this.closesAt,
    this.utcOffset,
    this.visitMinutes,
    this.travelMinutes = const {},
    this.popularity,
    this.recommended = false,
    this.offline = false,
    this.verifiedOn,
    this.source,
    this.directions,
    this.pickup,
    this.officialLink,
    this.reviews = const [],
    this.sample = false,
  });

  final String id;
  final String name;
  final PlaceCategory category;
  final String? city;

  /// Zero means free, which is different from unknown.
  final int? priceUsd;

  /// The price as charged there, with its currency.
  final String? localPrice;

  /// Straight-line distance from the port reference point.
  final double? distanceKm;

  /// Both null when the position is unknown; such a place gets no map pin.
  final double? latitude;
  final double? longitude;

  /// Opening hours in minutes after midnight, in the place's own time.
  final int? opensAt;
  final int? closesAt;

  /// The place's difference from UTC, needed to say whether it is open now.
  final Duration? utcOffset;

  final int? visitMinutes;

  /// Estimated journey time from the gate for each way of getting there.
  final Map<TravelMode, int> travelMinutes;

  /// Higher is more popular.
  final int? popularity;
  final bool recommended;
  final bool offline;
  final DateTime? verifiedOn;
  final String? source;
  final String? directions;
  final String? pickup;
  final String? officialLink;
  final List<PlaceReview> reviews;

  /// Made-up data for trying the screen. It must be labelled wherever shown.
  final bool sample;
}
