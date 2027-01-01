import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

/// The dock's rounded bar with a smooth dip under the raised circle.
class DockPainter extends CustomPainter {
  const DockPainter({
    required this.centre,
    required this.notch,
    required this.color,
    required this.edge,
  });

  final double centre;
  final double notch;
  final Color color;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppSpacing.radius),
        ),
      );
    final dip = Path()
      ..moveTo(centre - notch * 1.6, -1)
      ..cubicTo(centre - notch, 0, centre - notch, notch, centre, notch)
      ..cubicTo(
        centre + notch,
        notch,
        centre + notch,
        0,
        centre + notch * 1.6,
        -1,
      )
      ..close();
    final shape = Path.combine(PathOperation.difference, bar, dip);
    canvas
      ..drawPath(shape, Paint()..color = color)
      ..drawPath(
        shape,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke,
      );
  }

  @override
  bool shouldRepaint(DockPainter old) =>
      old.centre != centre || old.color != color || old.edge != edge;
}
