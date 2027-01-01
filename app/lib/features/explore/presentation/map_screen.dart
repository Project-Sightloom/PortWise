import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/sos_button.dart';
import '../domain/place.dart';
import '../domain/trip_selection.dart';
import 'place_sheet.dart';
import 'places_map.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.places, required this.trip});

  final List<Place> places;
  final TripSelection trip;

  Future<void> _select(BuildContext context, Place place) async {
    final details = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => PlaceSheet(place: place, trip: trip),
    );
    if (details != true || !context.mounted) return;
    await Navigator.pushNamed(
      context,
      AppRouter.place,
      arguments: (place, trip),
    );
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.small),
              child: Text(
                [
                  if (places.any((place) => place.sample)) labels.sampleNotice,
                  labels.mapNeedsInternet,
                ].join(' '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Expanded(
              child: PlacesMap(
                places: places,
                trip: trip,
                onSelect: (place) => _select(context, place),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
