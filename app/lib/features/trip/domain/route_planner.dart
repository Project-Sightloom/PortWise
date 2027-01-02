import 'package:latlong2/latlong.dart';

import '../../explore/domain/opening_hours.dart';
import '../../explore/domain/place.dart';
import 'travel_estimate.dart';
import 'trip.dart';
import 'trip_stop.dart';

/// Every order is tried, so the number of stops has to stay small.
const maxTripStops = 8;

/// Assumed when a place does not say how long a visit takes.
const assumedVisitMinutes = 60;

class RouteLeg {
  const RouteLeg({
    required this.stop,
    required this.travelMinutes,
    required this.waitMinutes,
    required this.arrival,
    required this.departure,
    required this.closed,
    required this.hoursKnown,
  });

  final TripStop stop;
  final int travelMinutes;

  /// Time spent waiting for the place to open.
  final int waitMinutes;

  /// Instants in UTC.
  final DateTime arrival;
  final DateTime departure;

  /// The place would shut before the visit ends.
  final bool closed;
  final bool hoursKnown;

  bool get visitAssumed => stop.visitMinutes == null;
}

class RoutePlan {
  const RoutePlan({
    required this.legs,
    required this.returnMinutes,
    required this.backAt,
    required this.latestBack,
    required this.unplaced,
  });

  final List<RouteLeg> legs;
  final int returnMinutes;

  /// When the ship would be reached.
  final DateTime backAt;

  /// All aboard minus the safety buffer.
  final DateTime latestBack;

  /// Stops with no position. They cannot be timed.
  final List<TripStop> unplaced;

  int get spareMinutes {
    final delta = latestBack.difference(backAt);
    // A partial minute late must never appear as zero minutes spare.
    return (delta.inMicroseconds / Duration.microsecondsPerMinute).floor();
  }

  bool get feasible =>
      spareMinutes >= 0 && unplaced.isEmpty && !legs.any((leg) => leg.closed);
}

/// The best order for [stops] from [start] and back to [trip]'s ship: as few
/// closed places as possible, then the earliest return. The order in which the
/// user picked them does not matter.
RoutePlan planRoute(
  Trip trip, {
  required DateTime now,
  List<TripStop>? stops,
  LatLng? start,
}) {
  final wanted = <TripStop>[
    ...stops ?? (trip.returning ? const [] : trip.remaining),
  ]..sort((a, b) => a.id.compareTo(b.id));
  final placed = [
    for (final stop in wanted)
      if (stop.latitude != null && stop.longitude != null) stop,
  ];
  final unplaced = [
    for (final stop in wanted)
      if (stop.latitude == null || stop.longitude == null) stop,
  ];
  final latestBack = trip.allAboard.subtract(
    Duration(minutes: trip.bufferMinutes),
  );

  RoutePlan? best;
  var bestClosed = 0;
  void search(
    List<RouteLeg> legs,
    List<TripStop> left,
    LatLng at,
    DateTime time,
    int closed,
  ) {
    // Adding stops never closes fewer places or gets back earlier, so an order
    // that is already no better than the best one is dropped.
    if (best case final found?
        when closed > bestClosed ||
            (closed == bestClosed && !time.isBefore(found.backAt))) {
      return;
    }
    if (left.isEmpty) {
      final home = roughMinutes(at, trip.ship, trip.mode);
      final backAt = time.add(Duration(minutes: home));
      if (best == null ||
          closed < bestClosed ||
          backAt.isBefore(best!.backAt)) {
        bestClosed = closed;
        best = RoutePlan(
          legs: List.of(legs),
          returnMinutes: home,
          backAt: backAt,
          latestBack: latestBack,
          unplaced: unplaced,
        );
      }
      return;
    }
    for (final (index, stop) in left.indexed) {
      final point = LatLng(stop.latitude!, stop.longitude!);
      final leg = _visit(stop, at, point, time, trip.mode);
      legs.add(leg);
      search(
        legs,
        [...left]..removeAt(index),
        point,
        leg.departure,
        closed + (leg.closed ? 1 : 0),
      );
      legs.removeLast();
    }
  }

  search(
    [],
    placed.take(maxTripStops).toList(),
    start ?? trip.position,
    now.toUtc(),
    0,
  );
  return best!;
}

RouteLeg _visit(
  TripStop stop,
  LatLng from,
  LatLng to,
  DateTime leave,
  TravelMode mode,
) {
  final travel = roughMinutes(from, to, mode);
  final arrival = leave.add(Duration(minutes: travel));
  final visit = stop.visitMinutes ?? assumedVisitMinutes;
  final opens = stop.opensAt;
  final closes = stop.closesAt;
  final offset = stop.utcOffset;
  var wait = 0;
  var closed = false;
  final known = opens != null && closes != null && offset != null;
  if (known && opens != closes) {
    final local = arrival.add(offset);
    final minute = local.hour * 60 + local.minute;
    final place = Place(
      id: stop.id,
      name: stop.name,
      category: PlaceCategory.attraction,
      opensAt: opens,
      closesAt: closes,
    );
    if (isOpenAt(place, minute) != true) wait = (opens - minute) % 1440;
    final openFor = (closes - (minute + wait)) % 1440;
    closed = visit > openFor;
  }
  return RouteLeg(
    stop: stop,
    travelMinutes: travel,
    waitMinutes: wait,
    arrival: arrival,
    departure: arrival.add(Duration(minutes: wait + visit)),
    closed: closed,
    hoursKnown: known,
  );
}
