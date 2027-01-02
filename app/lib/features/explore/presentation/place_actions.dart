import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../legal/presentation/developer_contact.dart';
import '../domain/explore_picks.dart';
import '../domain/place.dart';
import 'place_labels.dart';

/// Add to Trip, save, show on map, copy to share and report a mistake.
class PlaceActions extends StatelessWidget {
  const PlaceActions({super.key, required this.place, required this.picks});

  final Place place;
  final ExplorePicks picks;

  Future<void> _copy(BuildContext context) async {
    final labels = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(
        text: [
          place.name,
          if (place.sample) labels.sampleNotice,
          placeSummary(labels, place),
          ?place.officialLink,
        ].join('\n'),
      ),
    );
    messenger.showSnackBar(SnackBar(content: Text(labels.copied)));
  }

  Future<void> _correct(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(labels.suggestCorrection),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(labels.correctionHow(place.name)),
              const SizedBox(height: AppSpacing.section),
              const DeveloperContact(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: picks.changes,
      builder: (context, _) {
        final planned = picks.trip.contains(place.id);
        final saved = picks.saved.contains(place.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => picks.trip.toggle(place.id),
              child: Text(
                planned ? labels.removeFromTrip : labels.addToTrip,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Wrap(
              spacing: AppSpacing.small,
              children: [
                TextButton.icon(
                  onPressed: () => picks.saved.toggle(place.id),
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                  label: Text(saved ? labels.unsavePlace : labels.savePlace),
                ),
                if (place.latitude != null && place.longitude != null)
                  TextButton.icon(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRouter.map,
                      arguments: (<Place>[place], picks),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(labels.showMap),
                  ),
                TextButton.icon(
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy),
                  label: Text(labels.copyDetails),
                ),
                TextButton.icon(
                  onPressed: () => _correct(context),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(labels.suggestCorrection),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
