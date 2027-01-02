import 'package:latlong2/latlong.dart';

import '../data/port_directory.dart';
import 'port.dart';

/// The closest listed port, or null if none is within [withinKm].
Port? nearestPort(LatLng point, {double withinKm = 40}) {
  const distance = Distance();
  Port? nearest;
  var least = withinKm * 1000;
  for (final port in portDirectory) {
    final metres = distance.as(
      LengthUnit.Meter,
      point,
      LatLng(port.latitude, port.longitude),
    );
    if (metres <= least) {
      least = metres;
      nearest = port;
    }
  }
  return nearest;
}
