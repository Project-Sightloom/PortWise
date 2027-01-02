import 'package:material_ui/material_ui.dart';

import '../../../core/config/map_tiles.dart';
import '../../../core/theme/app_spacing.dart';

/// The map credit, which must stay visible on every map.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.bottomRight,
      child: ColoredBox(
        color: theme.colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.small / 2),
          child: Text(
            MapTiles.attribution,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.labelSmall,
          ),
        ),
      ),
    );
  }
}
