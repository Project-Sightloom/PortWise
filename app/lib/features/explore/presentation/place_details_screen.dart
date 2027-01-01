import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../domain/place.dart';
import '../domain/trip_selection.dart';
import 'place_labels.dart';

class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({
    super.key,
    required this.place,
    required this.trip,
  });

  final Place place;
  final TripSelection trip;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: place.name,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(placeSummary(labels, place)),
            const SizedBox(height: AppSpacing.section),
            if (place.sample) Text(labels.sampleNotice),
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
          ],
        ),
      ),
    );
  }
}
