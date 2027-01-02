import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import 'dock_item.dart';
import 'dock_painter.dart';

/// Floating bottom bar with a notch and a circle that jump to the chosen tab.
class CurvedDock extends StatelessWidget {
  const CurvedDock({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<DockItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  static const double _circle = AppSpacing.touchTarget;
  static const double _jump = AppSpacing.section;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final target = (rtl ? items.length - 1 - selected : selected).toDouble();
    return SafeArea(
      top: false,
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.readingWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.small,
              0,
              AppSpacing.small,
              AppSpacing.small,
            ),
            // Labels stop growing at 1.3, as in Material's navigation bar.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: target),
                duration: AppMotion.duration(context),
                curve: Curves.easeOutBack,
                builder: (context, position, child) {
                  final travel = (position - target).abs().clamp(0.0, 1.0);
                  final lift = math.sin(travel * math.pi) * _jump;
                  return LayoutBuilder(
                    builder: (context, bounds) {
                      final slot = bounds.maxWidth / items.length;
                      final centre = slot * (position + 0.5);
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            top: _circle / 2,
                            child: CustomPaint(
                              painter: DockPainter(
                                centre: centre,
                                notch: _circle / 2 + AppSpacing.small / 2,
                                color: colors.surface,
                                edge: colors.outlineVariant,
                              ),
                            ),
                          ),
                          Positioned(
                            left: centre - _circle / 2,
                            top: -lift,
                            width: _circle,
                            height: _circle,
                            child: IgnorePointer(
                              child: ExcludeSemantics(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    items[selected].icon,
                                    color: colors.onSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          child!,
                        ],
                      );
                    },
                  );
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (index, item) in items.indexed)
                      Expanded(
                        child: _DockButton(
                          item: item,
                          selected: index == selected,
                          onTap: () => onSelected(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final DockItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The selected icon is drawn in the raised circle instead.
              SizedBox(
                height: AppSpacing.touchTarget,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: selected ? null : Icon(item.icon, color: color),
                ),
              ),
              Text(
                item.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
