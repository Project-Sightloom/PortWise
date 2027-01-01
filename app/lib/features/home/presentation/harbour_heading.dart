import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';

/// Original vector artwork. No image download, decoding or animation loop.
class HarbourHeading extends StatelessWidget {
  const HarbourHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (MediaQuery.sizeOf(context).height >= 480) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AspectRatio(
              aspectRatio: 3,
              child: CustomPaint(painter: _HarbourPainter(theme.colorScheme)),
            ),
          ),
          const SizedBox(height: AppSpacing.small),
        ],
        Semantics(
          header: true,
          child: Text(
            AppLocalizations.of(context).localGuide,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _HarbourPainter extends CustomPainter {
  const _HarbourPainter(this.colors);

  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 100);
    final line = Paint()
      ..color = colors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = colors.secondary;
    const sun = Offset(231, 40);
    canvas.drawCircle(sun, 24, fill);
    canvas.drawCircle(sun, 24, line..color = colors.onSecondary);
    line.color = colors.primary;
    final tower = Path()
      ..moveTo(40, 77)
      ..lineTo(48, 30)
      ..lineTo(68, 30)
      ..lineTo(76, 77)
      ..close();
    canvas.drawPath(tower, fill..color = colors.surface);
    canvas.drawPath(tower, line);
    canvas.drawPath(
      Path()
        ..moveTo(44, 30)
        ..lineTo(72, 30)
        ..moveTo(50, 30)
        ..lineTo(50, 17)
        ..lineTo(66, 17)
        ..lineTo(66, 30)
        ..moveTo(46, 17)
        ..lineTo(58, 7)
        ..lineTo(70, 17)
        ..close(),
      line,
    );
    canvas.drawCircle(const Offset(58, 24), 4, fill..color = colors.secondary);
    canvas.drawPath(
      Path()
        ..moveTo(45, 48)
        ..lineTo(69, 37)
        ..lineTo(71, 48)
        ..lineTo(43, 59)
        ..close(),
      fill..color = colors.primary,
    );
    final ship = Path()
      ..moveTo(122, 60)
      ..lineTo(202, 60)
      ..lineTo(187, 77)
      ..lineTo(132, 77)
      ..close();
    canvas.drawPath(ship, fill);
    canvas.drawRect(const Rect.fromLTWH(131, 44, 20, 16), line);
    canvas.drawRect(const Rect.fromLTWH(158, 50, 30, 10), line);
    canvas.drawLine(const Offset(141, 35), const Offset(141, 44), line);
    canvas.drawLine(const Offset(8, 77), const Offset(292, 77), line);
    for (final x in [29.0, 129.0, 229.0]) {
      canvas.drawLine(Offset(x, 85), Offset(x + 42, 85), line);
      canvas.drawLine(Offset(x + 22, 92), Offset(x + 53, 92), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HarbourPainter oldDelegate) => colors != oldDelegate.colors;
}
