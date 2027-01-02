import 'package:latlong2/latlong.dart';

import '../../explore/domain/place.dart';

/// A place as seen from the user.
typedef Nearby = ({Place place, double metres, double bearing});

/// Places within [radiusMetres], nearest first. Those with no position are
/// left out.
List<Nearby> nearbyPlaces(List<Place> places, LatLng user, int radiusMetres) {
  const distance = Distance();
  final found = <Nearby>[
    for (final place in places)
      if ((place.latitude, place.longitude) case (final lat?, final lng?))
        (
          place: place,
          metres: distance.as(LengthUnit.Meter, user, LatLng(lat, lng)),
          bearing: (distance.bearing(user, LatLng(lat, lng)) + 360) % 360,
        ),
  ];
  return found.where((item) => item.metres <= radiusMetres).toList()
    ..sort((a, b) => a.metres.compareTo(b.metres));
}

/// How far to turn to face [bearing]: negative is left, -180 to 180.
double turnTo(double heading, double bearing) =>
    (bearing - heading + 540) % 360 - 180;

/// Where across the view a place sits, from 0 (left) to 1 (right), or null
/// when it is outside the camera's horizontal field of view.
double? screenPosition(double turn, double fieldOfView) =>
    turn.abs() > fieldOfView / 2 ? null : 0.5 + turn / fieldOfView;
