enum PlaceCategory { attraction, food, shopping, transport, medical, welfare }

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    this.priceUsd,
    this.distanceKm,
    this.latitude,
    this.longitude,
    this.sample = false,
  });

  /// Both null when the position is unknown; such a place gets no map pin.
  final double? latitude;
  final double? longitude;

  final String id;
  final String name;
  final PlaceCategory category;

  /// Null means unknown. Zero means free.
  final int? priceUsd;

  /// Distance from the selected gate. Null means unknown.
  final double? distanceKm;

  /// Made-up data for trying the screen. It must be labelled wherever shown.
  final bool sample;
}
