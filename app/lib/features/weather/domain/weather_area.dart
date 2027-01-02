import 'package:latlong2/latlong.dart';

import '../../ports/domain/port.dart';
import '../../ports/domain/nearest_port.dart';

/// Where a forecast is for. Two decimals at most, about a kilometre.
typedef WeatherArea = ({double latitude, double longitude});

WeatherArea portArea(Port port) => (
  latitude: (port.latitude * 100).round() / 100,
  longitude: (port.longitude * 100).round() / 100,
);

/// The forecast area for a trip. Near a listed port it is the port's own
/// position. Elsewhere it is rounded to about ten kilometres, so an exact
/// position never leaves the phone.
WeatherArea tripArea(LatLng ship) => switch (nearestPort(ship)) {
  final port? => portArea(port),
  null => (
    latitude: (ship.latitude * 10).round() / 10,
    longitude: (ship.longitude * 10).round() / 10,
  ),
};
