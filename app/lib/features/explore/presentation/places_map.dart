import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/map_tiles.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/place.dart';
import '../domain/trip_selection.dart';
import 'place_labels.dart';

/// OpenStreetMap with one pin per place whose position is known.
class PlacesMap extends StatelessWidget {
  const PlacesMap({
    super.key,
    required this.places,
    required this.trip,
    required this.onSelect,
  });

  final List<Place> places;
  final TripSelection trip;
  final ValueChanged<Place> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pins = [
      for (final place in places)
        if ((place.latitude, place.longitude) case (final lat?, final lng?))
          (place, LatLng(lat, lng)),
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: const LatLng(20, 0),
            initialZoom: 2,
            maxZoom: MapTiles.maxZoom,
            initialCameraFit: pins.isEmpty
                ? null
                : CameraFit.coordinates(
                    coordinates: [for (final pin in pins) pin.$2],
                    padding: const EdgeInsets.all(AppSpacing.touchTarget),
                    maxZoom: 15,
                  ),
          ),
          children: [
            TileLayer(
              urlTemplate: MapTiles.url,
              userAgentPackageName: MapTiles.appId,
            ),
            ListenableBuilder(
              listenable: trip,
              builder: (context, _) => MarkerLayer(
                markers: [
                  for (final (place, point) in pins)
                    Marker(
                      point: point,
                      width: AppSpacing.touchTarget,
                      height: AppSpacing.touchTarget,
                      child: IconButton.filled(
                        tooltip: place.name,
                        isSelected: trip.contains(place.id),
                        icon: Icon(categoryIcon(place.category)),
                        selectedIcon: const Icon(Icons.check),
                        onPressed: () => onSelect(place),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        // The credit must stay visible on the map.
        Align(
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
        ),
      ],
    );
  }
}
