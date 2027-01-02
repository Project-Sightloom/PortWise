import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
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
}
