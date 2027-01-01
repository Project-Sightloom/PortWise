import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// The user's approximate position, or null if it is refused or unavailable.
/// Asks for permission the first time. The position is not stored or sent.
Future<LatLng?> findUserLocation() async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    // Browsers have no last known position.
    final position =
        (kIsWeb ? null : await Geolocator.getLastKnownPosition()) ??
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 10),
          ),
        );
    return LatLng(position.latitude, position.longitude);
  } catch (_) {
    // Location switched off, timed out or unsupported: the map still works.
    return null;
  }
}
