import 'package:latlong2/latlong.dart';

import '../../explore/domain/place.dart';

/// Roads are longer than the straight line between two points.
const _detour = 1.3;

/// A rough journey time in minutes. No road or timetable data is connected, so
/// this must always be shown as an estimate.
int roughMinutes(LatLng from, LatLng to, TravelMode mode) {
  final km = const Distance().as(LengthUnit.Meter, from, to) / 1000 * _detour;
  if (km == 0) return 0;
  // Deliberately slow speeds, plus the usual wait for a vehicle.
  final (speed, wait) = switch (mode) {
    TravelMode.walk => (4.0, 0),
    TravelMode.taxi => (20.0, 10),
    TravelMode.transit => (12.0, 20),
  };
  return (km / speed * 60).ceil() + wait;
}
