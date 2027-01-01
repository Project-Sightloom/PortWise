import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import '../domain/trip_selection.dart';
import 'place_labels.dart';

/// Summary of a tapped pin. Returns true when full details are wanted.
class PlaceSheet extends StatelessWidget {
  const PlaceSheet({super.key, required this.place, required this.trip});

  final Place place;
  final TripSelection trip;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(place.name, style: Theme.of(context).textTheme.titleMedium),
            Text(placeSummary(labels, place)),
            const SizedBox(height: AppSpacing.section),
            ListenableBuilder(
              listenable: trip,
              builder: (context, _) => FilledButton(
                onPressed: () => trip.toggle(place.id),
                child: Text(
                  trip.contains(place.id)
                      ? labels.removeFromTrip
                      : labels.addToTrip,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(labels.viewDetails),
            ),
          ],
        ),
      ),
    );
  }
}
