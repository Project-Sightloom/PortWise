import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../core/net/website.dart';
import '../domain/explore_picks.dart';
import '../domain/place.dart';
import 'info_section.dart';
import 'place_actions.dart';
import 'place_labels.dart';

class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({
    super.key,
    required this.place,
    required this.picks,
  });

  final Place place;
  final ExplorePicks picks;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final opens = place.opensAt;
    final closes = place.closesAt;
    final verified = place.verifiedOn;
    return Scaffold(
      body: ReadingBody(
        title: place.name,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(placeSummary(labels, place)),
            if (place.sample) Text(labels.sampleNotice),
            const SizedBox(height: AppSpacing.section),
            PlaceActions(place: place, picks: picks),
            // No licensed photos are available yet.
            InfoSection(title: labels.photos, lines: [labels.noPhoto]),
            InfoSection(
              title: labels.price,
              lines: [priceLabel(labels, place.priceUsd), ?place.localPrice],
            ),
            InfoSection(
              title: labels.openingHours,
              lines: [
                opens == null || closes == null
                    ? labels.notKnown
                    : opens == closes
                    ? labels.openAllDay
                    : '${clockLabel(context, opens)} – '
                          '${clockLabel(context, closes)}',
              ],
            ),
            InfoSection(
              title: labels.gettingThere,
              lines: [
                for (final entry in place.travelMinutes.entries)
                  '${travelLabel(labels, entry.key)}: '
                      '${labels.aboutMinutes('${entry.value}')}',
                ?place.directions,
                if (place.travelMinutes.isEmpty && place.directions == null)
                  labels.notKnown,
              ],
            ),
            InfoSection(
              title: labels.pickupPoint,
              lines: [place.pickup ?? labels.notKnown],
            ),
            InfoSection(
              title: labels.officialLink,
              lines: [place.officialLink ?? labels.notKnown],
            ),
            if (secureWebsite(place.officialLink) case final link?)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (!await openWebsite(link)) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(labels.linkFailed)),
                      );
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: Text(labels.linkOpen),
                ),
              ),
            InfoSection(
              title: labels.sailorReviews,
              lines: [
                for (final review in place.reviews)
                  '${review.author}: ${review.text}',
                if (place.reviews.isEmpty) labels.noReviews,
              ],
            ),
            InfoSection(
              title: labels.sourceHeading,
              lines: [
                place.source ?? labels.notKnown,
                verified == null
                    ? labels.notVerified
                    : labels.verifiedDate(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(verified),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
