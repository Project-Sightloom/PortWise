import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/trip.dart';
import 'expenses_section.dart';
import 'trip_labels.dart';

/// A finished trip with its visited stops and expenses.
class PastTripTile extends StatelessWidget {
  const PastTripTile({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: AppSpacing.section),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      title: Text(portDate(context, trip.allAboard, trip.portOffset)),
      subtitle: Text(
        labels.tripProgress('${trip.visited.length}', '${trip.stops.length}'),
      ),
      children: [
        if (trip.stops.any((s) => s.sample)) Text(labels.sampleNotice),
        for (final stop in trip.stops)
          if (trip.visited.contains(stop.id)) Text(stop.name),
        const SizedBox(height: AppSpacing.small),
        ExpensesSection(trip: trip),
      ],
    );
  }
}
