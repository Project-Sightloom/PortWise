import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_scope.dart';
import 'choose_theme.dart';

/// Pull [child] down past [threshold] and let go to switch between the light
/// and dark themes. A shorter pull springs back. [child] stays tappable.
class ThemeCord extends StatefulWidget {
  const ThemeCord({super.key, required this.child});

  static const double threshold = 48;

  final Widget child;

  @override
  State<ThemeCord> createState() => _ThemeCordState();
}

class _ThemeCordState extends State<ThemeCord> {
  double _pull = 0;
  bool _dragging = false;

  void _release() {
    final pulled = _pull;
    setState(() {
      _pull = 0;
      _dragging = false;
    });
    final controller = ThemeScope.maybeOf(context);
    if (pulled < ThemeCord.threshold || controller == null) return;
    final dark = Theme.of(context).brightness == Brightness.dark;
    unawaited(
      chooseTheme(context, controller, dark ? ThemeMode.light : ThemeMode.dark),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ThemeScope.maybeOf(context) == null) return widget.child;
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) => setState(() => _dragging = true),
      onVerticalDragUpdate: (details) => setState(() {
        _pull = math.max(
          0,
          math.min(_pull + details.delta.dy, ThemeCord.threshold * 1.5),
        );
      }),
      onVerticalDragEnd: (_) => _release(),
      onVerticalDragCancel: () => setState(() {
        _pull = 0;
        _dragging = false;
      }),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _pull / 2),
        duration: _dragging ? Duration.zero : AppMotion.duration(context) * 2,
        curve: Curves.elasticOut,
        child: widget.child,
        builder: (context, stretch, child) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 0,
              child: SizedBox(
                width: 2,
                height: math.max(0, AppSpacing.small + stretch),
                child: ColoredBox(color: color),
              ),
            ),
            Transform.translate(offset: Offset(0, stretch), child: child),
            // The bead that shows there is a cord to pull.
            Positioned(
              bottom: -stretch,
              child: IgnorePointer(
                child: SizedBox.square(
                  dimension: AppSpacing.small,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
