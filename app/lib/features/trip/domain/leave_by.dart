import 'dart:math' as math;

import 'return_reminders.dart';
import 'route_planner.dart';
import 'travel_estimate.dart';
import 'trip.dart';

/// The latest time to set off for the ship. It allows for the longer of the
/// journeys from here and from the last planned stop, so that going on to a
/// farther stop never makes the reminder late.
DateTime leaveBy(Trip trip, RoutePlan plan) => departureFor(
  trip.allAboard,
  trip.bufferMinutes,
  math.max(
    plan.returnMinutes,
    roughMinutes(trip.position, trip.ship, trip.mode),
  ),
);
