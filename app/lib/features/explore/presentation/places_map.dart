import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/map_tiles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/map_area.dart';
import '../../ports/domain/port.dart';
import '../domain/place.dart';
import '../domain/place_list.dart';
import 'map_attribution.dart';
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
    this.port,
  });

  final List<Place> places;
  final PlaceList trip;
  final ValueChanged<Place> onSelect;
  final LatLng? user;
  final Port? port;

  /// Stops zooming out to a whole country or the world.
  static const _areaMinZoom = 7.0;

  Future<void> _choose(BuildContext context, List<Place> places) async {
    if (places.length == 1) {
      onSelect(places.first);
      return;
    }
    final picked = await showModalBottomSheet<Place>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => ListView(
        shrinkWrap: true,
        children: [
          for (final p in places)
            ListTile(
              leading: Icon(categoryIcon(p.category)),
              title: Text(p.name),
              trailing: trip.contains(p.id) ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(sheet, p),
            ),
        ],
      ),
    );
    if (context.mounted && picked != null) onSelect(picked);
  }

  // Collapse nearby touch targets at this zoom. Recalculate on camera changes.
  List<Marker> _markers(BuildContext context, List<(Place, LatLng)> pins) {
    final camera = MapCamera.of(context);
    const size = AppSpacing.touchTarget;
    final groups = <(Offset, LatLng, List<Place>)>[];
    for (final (place, point) in pins) {
      final offset = camera.latLngToScreenOffset(point);
      final nearby = groups.where((g) {
        final d = g.$1 - offset;
        return d.dx.abs() < size && d.dy.abs() < size;
      }).firstOrNull;
      if (nearby == null) {
        groups.add((offset, point, [place]));
      } else {
        nearby.$3.add(place);
      }
    }
    final scheme = Theme.of(context).colorScheme;
    return [
      for (final (_, point, group) in groups)
        Marker(
          point: point,
          width: size,
          height: size,
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: group.any((p) => trip.contains(p.id))
                  ? scheme.secondary
                  : scheme.primary,
              foregroundColor: group.any((p) => trip.contains(p.id))
                  ? scheme.onSecondary
                  : scheme.onPrimary,
            ),
            tooltip: group.length > 1
                ? '${AppLocalizations.of(context).viewList} (${group.length})'
                : group.first.name,
            icon: group.length > 1
                ? FittedBox(
                    child: Text(
                      '${group.length}',
                      style: TextStyle(
                        color: group.any((p) => trip.contains(p.id))
                            ? scheme.onSecondary
                            : scheme.onPrimary,
                      ),
                    ),
                  )
                : Icon(
                    trip.contains(group.first.id)
                        ? Icons.check
                        : categoryIcon(group.first.category),
                  ),
            onPressed: () => _choose(context, group),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pins = [
      for (final place in places)
        if ((place.latitude, place.longitude) case (final lat?, final lng?))
          (place, LatLng(lat, lng)),
    ];
    final portPoint = port == null
        ? null
        : LatLng(port!.latitude, port!.longitude);
    final area = switch (user) {
      final centre? => LatLngBounds(mapArea(centre).$1, mapArea(centre).$2),
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: FlutterMap(
            options: MapOptions(
              initialCenter: user ?? portPoint ?? const LatLng(20, 0),
              initialZoom: portPoint != null
                  ? 12
                  : user == null
                  ? 2
                  : 9,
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
              ColorFiltered(
                colorFilter: theme.brightness == Brightness.dark
                    ? const ColorFilter.matrix(<double>[
                        -.82,
                        0,
                        0,
                        0,
                        223,
                        0,
                        -.78,
                        0,
                        0,
                        232,
                        0,
                        0,
                        -.68,
                        0,
                        223,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ])
                    : const ColorFilter.mode(
                        Colors.transparent,
                        BlendMode.srcOver,
                      ),
                child: TileLayer(
                  urlTemplate: MapTiles.url,
                  userAgentPackageName: MapTiles.appId,
                ),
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
                    if (portPoint != null)
                      Marker(
                        point: portPoint,
                        width: 40,
                        height: 40,
                        child: CircleAvatar(
                          backgroundColor: theme.colorScheme.secondary,
                          child: Icon(
                            Icons.anchor,
                            semanticLabel: port!.name,
                            color: theme.colorScheme.onSecondary,
                          ),
                        ),
                      ),
                    ..._markers(context, pins),
                  ],
                ),
              ),
            ],
          ),
        ),
        const MapAttribution(),
      ],
    );
  }
}
