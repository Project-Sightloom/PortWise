import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/user_location.dart';
import '../domain/map_area.dart';
import '../domain/place.dart';
import '../domain/explore_picks.dart';
import 'place_sheet.dart';
import 'places_map.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.places,
    required this.picks,
    this.locate = findUserLocation,
  });

  final List<Place> places;
  final ExplorePicks picks;
  final Future<LatLng?> Function() locate;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final Future<LatLng?> _user = widget.locate();

  Future<void> _select(Place place) async {
    final details = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => PlaceSheet(place: place, trip: widget.picks.trip),
    );
    if (details != true || !mounted) return;
    await Navigator.pushNamed(
      context,
      AppRouter.place,
      arguments: (place, widget.picks),
    );
  }

  bool _allFar(LatLng user) {
    final points = [
      for (final place in widget.places)
        if ((place.latitude, place.longitude) case (final lat?, final lng?))
          LatLng(lat, lng),
    ];
    return points.isNotEmpty &&
        !points.any((point) => insideMapArea(user, point));
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(labels.mapTitle),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.small),
            child: SosButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<LatLng?>(
          future: _user,
          builder: (context, snapshot) {
            // The map takes its starting point once, so wait for the answer.
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final user = snapshot.data;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.small),
                  child: Text(
                    [
                      if (widget.places.any((place) => place.sample))
                        labels.sampleNotice,
                      labels.mapNeedsInternet,
                      if (user != null && _allFar(user)) labels.mapPlacesFar,
                    ].join(' '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: PlacesMap(
                    places: widget.places,
                    trip: widget.picks.trip,
                    user: user,
                    onSelect: _select,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
