import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/map_tiles.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/map_area.dart';
import '../domain/place.dart';
import '../domain/trip_selection.dart';
import 'place_labels.dart';

/// OpenStreetMap with one pin per place whose position is known. With the
/// user's position, the map is held to the area around them.
class PlacesMap extends StatelessWidget {
  const PlacesMap({
    super.key,
    required this.places,
    required this.trip,
    required this.onSelect,
    this.user,
  });

  final List<Place> places;
  final TripSelection trip;
  final ValueChanged<Place> onSelect;
  final LatLng? user;

  /// Stops zooming out to a whole country or the world.
  static const _areaMinZoom = 7.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pins = [
      for (final place in places)
        if ((place.latitude, place.longitude) case (final lat?, final lng?))
          (place, LatLng(lat, lng)),
    ];
    final area = switch (user) {
      final centre? => LatLngBounds(mapArea(centre).$1, mapArea(centre).$2),
      null => null,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: user ?? const LatLng(20, 0),
            initialZoom: user == null ? 2 : 9,
            minZoom: user == null ? null : _areaMinZoom,
            maxZoom: MapTiles.maxZoom,
            cameraConstraint: area == null
                ? const CameraConstraint.unconstrained()
                : CameraConstraint.containCenter(bounds: area),
            initialCameraFit: user != null || pins.isEmpty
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
                  if (user case final point?)
                    Marker(
                      point: point,
                      child: Icon(
                        Icons.my_location,
                        color: theme.colorScheme.primary,
                      ),
                    ),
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
