import 'dart:math' as math;

/// A sensor reading along the phone's right, top and screen-out axes.
typedef Vector3 = ({double x, double y, double z});

/// Earth's field is roughly this strong in microtesla. Outside it, metal or a
/// magnet nearby is disturbing the compass.
const _minField = 20.0;
const _maxField = 70.0;

/// The compass direction the back camera faces, in degrees clockwise from
/// magnetic north. Null when the readings cannot be trusted. [gravity] is the
/// accelerometer reading at rest, which points up (Android's convention).
double? cameraHeading(Vector3 gravity, Vector3 magnetic) {
  final field = _length(magnetic);
  if (field < _minField || field > _maxField) return null;
  final east = _cross(magnetic, gravity);
  final eastLength = _length(east);
  if (eastLength < 1) return null;
  final up = _length(gravity);
  final north = _cross(
    (x: gravity.x / up, y: gravity.y / up, z: gravity.z / up),
    (x: east.x / eastLength, y: east.y / eastLength, z: east.z / eastLength),
  );
  // The camera looks along the negative z axis.
  final toEast = -east.z / eastLength;
  final toNorth = -north.z;
  // Pointing almost straight up or down has no clear direction.
  if (toEast * toEast + toNorth * toNorth < 0.1) return null;
  return (math.atan2(toEast, toNorth) * 180 / math.pi + 360) % 360;
}

Vector3 _cross(Vector3 a, Vector3 b) => (
  x: a.y * b.z - a.z * b.y,
  y: a.z * b.x - a.x * b.z,
  z: a.x * b.y - a.y * b.x,
);

double _length(Vector3 v) => math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z);
