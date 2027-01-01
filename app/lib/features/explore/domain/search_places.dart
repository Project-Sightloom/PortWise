import 'place.dart';

/// Filters by name and category. An unknown price never counts as free.
List<Place> searchPlaces(
  List<Place> places, {
  String query = '',
  PlaceCategory? category,
  bool freeOnly = false,
}) {
  final needle = query.trim().toLowerCase();
  return [
    for (final place in places)
      if (place.name.toLowerCase().contains(needle) &&
          (category == null || place.category == category) &&
          (!freeOnly || place.priceUsd == 0))
        place,
  ];
}
