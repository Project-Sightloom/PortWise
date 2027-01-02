import 'dart:convert';

import 'package:flutter/services.dart';

import '../../ports/data/port_directory.dart';
import '../domain/place.dart';

typedef PlaceLoader = Future<List<Place>> Function();

/// GeoNames features, not verified access points. Distances are from
/// the directory coordinates and never from a guessed gate or user GPS.
List<Place>? _cached;
Future<List<Place>> loadPlacesDirectory() async {
  if (_cached case final entries?) return entries;
  final raw =
      jsonDecode(await rootBundle.loadString('assets/places.json')) as Map;
  final places = <Place>[];
  for (final port in portDirectory) {
    for (final row in raw[port.code] as List) {
      final id = row[0] as String;
      places.add(
        Place(
          id: '${port.code}/$id',
          name: row[1] as String,
          city: port.name,
          latitude: (row[2] as num).toDouble(),
          longitude: (row[3] as num).toDouble(),
          category: PlaceCategory.values.byName(row[4] as String),
          distanceKm: (row[5] as num).toDouble(),
          offline: true,
          source: 'GeoNames · geonames.org/$id · CC BY 4.0',
        ),
      );
    }
  }
  return _cached = List.unmodifiable(places);
}

List<Place> placesForPort(List<Place> places, String? code) => [
  for (final p in places)
    if (p.id.startsWith('$code/') || !p.id.contains('/')) p,
];
