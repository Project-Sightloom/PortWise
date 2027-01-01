import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Brief moving highlights over the existing wake and sun path. Coordinates
/// are fractions of the approved portrait artwork, independent of screen size.
class WaterGlints extends CustomPainter {
  const WaterGlints(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final envelope = math.sin(math.pi * progress);
    if (envelope <= 0.001) return;
    final pen = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 38; i++) {
      final wake = i.isOdd;
      final depth = (i * 0.618 + progress * (wake ? 0.18 : 0.035)) % 1;
      final ripple = math.sin(i * 13.7 + progress * 7);
      final x = wake
          ? 0.26 - depth * 0.13 + 0.025 * ripple
          : 0.83 + (0.015 + depth * 0.05) * ripple;
      final y = wake ? 0.792 + depth * 0.076 : 0.637 + depth * 0.21;
      final strength = envelope * (1 - ripple.abs()) * 0.65;
      pen
        ..strokeWidth = size.width * (0.001 + depth * 0.002)
        ..color = Colors.white.withValues(alpha: strength);
      final centre = Offset(size.width * x, size.height * y);
      final dx = Offset(size.width * (0.004 + depth * 0.012), 0);
      canvas.drawLine(centre - dx, centre + dx, pen);
    }
  }

  @override
  bool shouldRepaint(WaterGlints oldDelegate) => progress != oldDelegate.progress;
}
