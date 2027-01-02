import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:navyrix/features/trip/domain/leave_by.dart';
import 'package:navyrix/features/trip/domain/trip.dart';
import 'package:navyrix/features/trip/domain/route_planner.dart';
import 'package:navyrix/features/trip/domain/trip_stop.dart';

void main() {
  final now = DateTime.utc(2027, 1, 2, 4);
  const near = TripStop(id: 'b', name: 'Near', latitude: 0, longitude: 0.01);
  const far = TripStop(id: 'a', name: 'Far', latitude: 0, longitude: 0.05);

  Trip trip(List<TripStop> stops, {int hours = 10}) => Trip(
    id: 't',
    ship: const LatLng(0, 0),
    allAboard: now.add(Duration(hours: hours)),
    stops: stops,
  );

  test('even one second over the buffer is late', () {
    RoutePlan returning(int seconds) => RoutePlan(
      legs: const [],
      unplaced: const [],
      returnMinutes: 0,
      latestBack: now,
      backAt: now.add(Duration(seconds: seconds)),
    );
    expect(returning(0).feasible, isTrue);
    expect(returning(1).spareMinutes, -1);
    expect(returning(59).feasible, isFalse);
    expect(returning(60).spareMinutes, -1);
  });

  test('the order of picking does not change the route', () {
    final first = planRoute(trip(const [near, far]), now: now);
    final second = planRoute(trip(const [far, near]), now: now);
    expect(
      first.legs.map((leg) => leg.stop.id),
      second.legs.map((leg) => leg.stop.id),
    );
    expect(first.feasible, isTrue);
  });

  test('a plan that cannot get back in time is declined', () {
    expect(planRoute(trip(const [near], hours: 1), now: now).feasible, isFalse);
  });

  test('a stop with no position cannot be planned', () {
    const unknown = TripStop(id: 'c', name: 'Unknown');
    final plan = planRoute(trip(const [near, unknown]), now: now);
    expect(plan.unplaced, [unknown]);
    expect(plan.feasible, isFalse);
  });

  test('skipping a stop recalculates and keeps expenses', () {
    final before = trip(const [near, far]);
    final after = before.copyWith(skipped: {'a'});
    expect(planRoute(after, now: now).legs.single.stop.id, 'b');
    expect(after.expenses, before.expenses);
  });

  test('leaving early enough counts the longer journey back', () {
    // At the ship now, but the last stop is far away.
    final active = trip(const [far]);
    final plan = planRoute(active, now: now);
    expect(plan.returnMinutes, greaterThan(0));
    expect(
      leaveBy(active, plan),
      plan.latestBack.subtract(Duration(minutes: plan.returnMinutes)),
    );
  });

  test('the chosen order gets back no later than any other order', () {
    const stops = [
      near,
      far,
      TripStop(
        id: 'c',
        name: 'Opens later',
        latitude: 0.02,
        longitude: 0.02,
        opensAt: 300,
        closesAt: 720,
        utcOffset: Duration.zero,
      ),
      TripStop(id: 'd', name: 'North', latitude: 0.06, longitude: 0),
    ];
    final best = planRoute(trip(stops), now: now);
    expect(best.legs.length, 4);
    for (final first in stops) {
      for (final second in stops) {
        if (first == second) continue;
        // Two legs fixed by hand, then the best of the rest.
        final start = planRoute(trip([first]), now: now).legs.single;
        final then = planRoute(
          trip([second]),
          now: start.departure,
          start: LatLng(first.latitude!, first.longitude!),
        ).legs.single;
        final rest = planRoute(
          trip([
            for (final stop in stops)
              if (stop != first && stop != second) stop,
          ]),
          now: then.departure,
          start: LatLng(second.latitude!, second.longitude!),
        );
        expect(rest.backAt.isBefore(best.backAt), isFalse);
      }
    }
  });
}
