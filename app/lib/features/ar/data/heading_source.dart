import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../domain/heading.dart';

/// Camera headings while listened to; null while unreliable.
typedef HeadingSource = Stream<double?> Function();

/// Android only: other platforms report no heading, so no arrows are drawn.
Stream<double?> deviceHeadings() {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return Stream.value(null);
  }
  Vector3? gravity;
  Vector3? magnetic;
  StreamSubscription<AccelerometerEvent>? accelerometer;
  StreamSubscription<MagnetometerEvent>? magnetometer;
  late final StreamController<double?> controller;

  // Damps hand shake and sensor noise.
  Vector3 smooth(Vector3? old, double x, double y, double z) => old == null
      ? (x: x, y: y, z: z)
      : (
          x: old.x + (x - old.x) * 0.15,
          y: old.y + (y - old.y) * 0.15,
          z: old.z + (z - old.z) * 0.15,
        );

  void fail(Object _) => controller.add(null);

  controller = StreamController<double?>(
    onListen: () {
      accelerometer = accelerometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen((e) => gravity = smooth(gravity, e.x, e.y, e.z), onError: fail);
      magnetometer =
          magnetometerEventStream(
            samplingPeriod: SensorInterval.uiInterval,
          ).listen((e) {
            magnetic = smooth(magnetic, e.x, e.y, e.z);
            final down = gravity;
            if (down != null) controller.add(cameraHeading(down, magnetic!));
          }, onError: fail);
    },
    onCancel: () async {
      await accelerometer?.cancel();
      await magnetometer?.cancel();
    },
  );
  return controller.stream;
}
