import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:navyrix/features/ar/domain/heading.dart';
import 'package:navyrix/features/ar/domain/nearby.dart';
import 'package:navyrix/features/explore/domain/place.dart';

void main() {
  // Phone upright: gravity reads along the top of the screen.
  const upright = (x: 0.0, y: 9.8, z: 0.0);

  test('heading follows the way the camera faces', () {
    expect(cameraHeading(upright, (x: 0, y: -30, z: -30)), closeTo(0, 0.5));
    expect(cameraHeading(upright, (x: -30, y: -30, z: 0)), closeTo(90, 0.5));
  });

  test('no heading near metal or when lying flat', () {
    expect(cameraHeading(upright, (x: 0, y: -200, z: -200)), isNull);
    expect(cameraHeading((x: 0, y: 0, z: 9.8), (x: 0, y: 30, z: -30)), isNull);
  });

  test('turns wrap around north', () {
    expect(turnTo(350, 10), 20);
    expect(turnTo(10, 350), -20);
    expect(screenPosition(0, 45), 0.5);
    expect(screenPosition(30, 45), isNull);
  });

  test('only places with a position inside the radius are nearby', () {
    const near = Place(
      id: 'a',
      name: 'Near',
      category: PlaceCategory.food,
      latitude: 0,
      longitude: 0.001,
    );
    const far = Place(
      id: 'b',
      name: 'Far',
      category: PlaceCategory.food,
      latitude: 0,
      longitude: 1,
    );
    const unknown = Place(
      id: 'c',
      name: 'Unknown',
      category: PlaceCategory.food,
    );
    final found = nearbyPlaces(
      const [far, unknown, near],
      const LatLng(0, 0),
      500,
    );
    expect(found.single.place.id, 'a');
    expect(found.single.bearing, closeTo(90, 0.5));
  });
}
