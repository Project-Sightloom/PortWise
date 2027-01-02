import '../../explore/domain/place.dart';
import 'route_planner.dart';
import 'trip.dart';
import 'trip_stop.dart';

/// Rule-based suggestions: recommended and popular places first, added one at
/// a time while the whole route still gets back in time. Places with unknown
/// position or hours are never suggested.
List<TripStop> suggestStops(
  Trip trip,
  List<Place> places, {
  required DateTime now,
  Set<PlaceCategory> interests = const {},
  int limit = 4,
}) {
  final candidates = [
    for (final place in places)
      if (place.latitude != null &&
          place.opensAt != null &&
          place.closesAt != null &&
          place.utcOffset != null &&
          (interests.isEmpty || interests.contains(place.category)))
        place,
  ];
  int rank(Place place) =>
      (place.recommended ? 1000 : 0) + (place.popularity ?? 0);
  candidates.sort((a, b) => rank(b).compareTo(rank(a)));

  final chosen = <TripStop>[];
  for (final place in candidates) {
    if (chosen.length >= limit) break;
    final next = [...chosen, TripStop.fromPlace(place)];
    final plan = planRoute(trip, now: now, stops: next, start: trip.ship);
    if (plan.feasible) chosen.add(next.last);
  }
  return chosen;
}
