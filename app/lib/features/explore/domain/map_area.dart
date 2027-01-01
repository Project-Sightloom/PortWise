import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// How far from the user the map can be moved.
const mapRadiusMiles = 100;

const _radiusKm = mapRadiusMiles * 1.609344;
const _kmPerDegree = 111.32;

/// South-west and north-east corners of the square reaching [mapRadiusMiles]
/// from [centre] in each direction.
(LatLng, LatLng) mapArea(LatLng centre) {
  const latitudeSpan = _radiusKm / _kmPerDegree;
  // A degree of longitude shrinks towards the poles.
  final longitudeSpan =
      latitudeSpan /
      math.max(math.cos(centre.latitude * math.pi / 180).abs(), 0.01);
  return (
    LatLng(
      math.max(centre.latitude - latitudeSpan, -85),
      math.max(centre.longitude - longitudeSpan, -180),
    ),
    LatLng(
      math.min(centre.latitude + latitudeSpan, 85),
      math.min(centre.longitude + longitudeSpan, 180),
    ),
  );
}

bool insideMapArea(LatLng centre, LatLng point) {
  final (southWest, northEast) = mapArea(centre);
  return point.latitude >= southWest.latitude &&
      point.latitude <= northEast.latitude &&
      point.longitude >= southWest.longitude &&
      point.longitude <= northEast.longitude;
}
