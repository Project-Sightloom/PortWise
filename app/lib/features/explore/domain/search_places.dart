import 'opening_hours.dart';
import 'place.dart';
import 'place_query.dart';

/// A check older than this is no longer called recent.
const recentVerification = Duration(days: 90);

/// Filters and sorts. An unknown value never passes a filter that needs it,
/// and unknown values sort last.
List<Place> searchPlaces(
  List<Place> places,
  PlaceQuery query, {
  required DateTime now,
  Set<String> saved = const {},
}) {
  final needle = query.text.trim().toLowerCase();

  bool matches(Place place) {
    if (needle.isNotEmpty &&
        !'${place.name} ${place.city ?? ''}'.toLowerCase().contains(needle)) {
      return false;
    }
    if (query.category != null && place.category != query.category) {
      return false;
    }
    if (query.maxPriceUsd case final max?) {
      final price = place.priceUsd;
      if (price == null || price > max) return false;
    }
    if (query.maxKm case final max?) {
      final km = place.distanceKm;
      if (km == null || km > max) return false;
    }
    if (query.openAt case final minute?) {
      if (isOpenAt(place, minute) != true) return false;
    } else if (query.openNow && isOpenNow(place, now) != true) {
      return false;
    }
    if (query.mode case final mode?) {
      if (!place.travelMinutes.containsKey(mode)) return false;
    }
    if (query.maxVisitMinutes case final max?) {
      final visit = place.visitMinutes;
      if (visit == null || visit > max) return false;
    }
    if (query.recommendedOnly && !place.recommended) return false;
    if (query.recentOnly) {
      final verified = place.verifiedOn;
      if (verified == null || now.difference(verified) > recentVerification) {
        return false;
      }
    }
    if (query.offlineOnly && !place.offline) return false;
    return !query.savedOnly || saved.contains(place.id);
  }

  // Smaller sorts first.
  num? rank(Place place) => switch (query.sort) {
    PlaceSort.nearest => place.distanceKm,
    PlaceSort.cheapest => place.priceUsd,
    PlaceSort.popular => switch (place.popularity) {
      final score? => -score,
      null => null,
    },
  };

  return places.where(matches).toList()..sort((a, b) {
    final first = rank(a);
    final second = rank(b);
    if (first == null || second == null) {
      if (first == null && second == null) return a.name.compareTo(b.name);
      return first == null ? 1 : -1;
    }
    final order = first.compareTo(second);
    return order != 0 ? order : a.name.compareTo(b.name);
  });
}
