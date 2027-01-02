import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

typedef Fix = ({LatLng point, double accuracy});

/// Live positions while listened to. Errors when location is refused or off.
typedef PositionSource = Stream<Fix> Function();

Stream<Fix> devicePositions() async* {
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw StateError('Location refused');
  }
  yield* Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    ),
  ).map(
    (position) => (
      point: LatLng(position.latitude, position.longitude),
      accuracy: position.accuracy,
    ),
  );
}
