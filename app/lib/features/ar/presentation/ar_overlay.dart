import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/nearby.dart';

/// Labels over the camera for places in view, and an arrow towards the pinned
/// one when it is out of view.
class ArOverlay extends StatelessWidget {
  const ArOverlay({
    super.key,
    required this.nearby,
    required this.heading,
    required this.pinned,
    required this.onSelect,
  });

  final List<Nearby> nearby;
  final double heading;
  final String? pinned;
  final ValueChanged<Nearby> onSelect;

  /// Typical for a phone's main camera, not measured per device.
  static const _portraitView = 45.0;
  static const _landscapeView = 65.0;

  /// More than this hides the camera view.
  static const _maxLabels = 5;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final view = MediaQuery.orientationOf(context) == Orientation.portrait
        ? _portraitView
        : _landscapeView;
    // The pinned place is never crowded out.
    final ordered = [
      ...nearby.where((item) => item.place.id == pinned),
      ...nearby.where((item) => item.place.id != pinned),
    ];
    final seen = [
      for (final item in ordered)
        if (screenPosition(turnTo(heading, item.bearing), view) case final x?)
          (item, x),
    ].take(_maxLabels).toList();
    final target = ordered.where((item) => item.place.id == pinned).firstOrNull;
    final turn = target == null ? null : turnTo(heading, target.bearing);
    return LayoutBuilder(
      builder: (context, bounds) {
        final width = bounds.maxWidth * 0.6;
        return Stack(
          children: [
            // Each label gets its own row, so labels never overlap.
            for (final (row, (item, x)) in seen.indexed)
              Positioned(
                top: AppSpacing.small + row * (AppSpacing.touchTarget + 8),
                left: (x * bounds.maxWidth - width / 2).clamp(
                  0,
                  bounds.maxWidth - width,
                ),
                width: width,
                child: Center(
                  child: FilledButton.tonal(
                    onPressed: () => onSelect(item),
                    child: Text(
                      '${item.place.name} · '
                      '${labels.arMetres('${item.metres.round()}')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            if (turn != null && screenPosition(turn, view) == null)
              Align(
                alignment: turn < 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Semantics(
                  liveRegion: true,
                  label: turn < 0 ? labels.arTurnLeft : labels.arTurnRight,
                  child: Card(
                    child: Icon(
                      turn < 0 ? Icons.arrow_back : Icons.arrow_forward,
                      // Arrows point the physical way to turn in every locale.
                      textDirection: TextDirection.ltr,
                      size: AppSpacing.touchTarget,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
