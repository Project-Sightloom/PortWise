import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/status_panel.dart';
import '../data/sample_places.dart';
import '../domain/place.dart';
import '../domain/search_places.dart';
import '../domain/trip_selection.dart';
import 'my_trip_bar.dart';
import 'place_card.dart';
import 'place_filters.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.trip,
    this.allowSample = kDebugMode,
  });

  final TripSelection trip;

  /// Whether the labelled test places can be previewed. Off in release builds.
  final bool allowSample;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<Place> _places = const [];
  String _query = '';
  PlaceCategory? _category;
  bool _freeOnly = false;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.trip,
      builder: (context, _) => Scaffold(
        body: ReadingBody(
          title: labels.navExplore,
          actions: const [SosButton()],
          child: _places.isEmpty ? _empty(labels) : _results(labels),
        ),
        bottomNavigationBar: widget.trip.count == 0
            ? null
            : MyTripBar(count: widget.trip.count, onClear: widget.trip.clear),
      ),
    );
  }

  Widget _empty(AppLocalizations labels) => StatusPanel(
    icon: const Icon(Icons.explore_outlined),
    title: labels.noPlaces,
    message: labels.noPlacesMessage,
    action: widget.allowSample
        ? TextButton(
            onPressed: () => setState(() => _places = samplePlaces),
            child: Text(labels.samplePlaces, textAlign: TextAlign.center),
          )
        : null,
  );

  Widget _results(AppLocalizations labels) {
    final found = searchPlaces(
      _places,
      query: _query,
      category: _category,
      freeOnly: _freeOnly,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(labels.sampleNotice),
        const SizedBox(height: AppSpacing.section),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(
            context,
            AppRouter.map,
            arguments: (found, widget.trip),
          ),
          icon: const Icon(Icons.map_outlined),
          label: Text(labels.showMap),
        ),
        const SizedBox(height: AppSpacing.section),
        TextField(
          decoration: InputDecoration(
            labelText: labels.exploreSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.section),
        PlaceFilters(
          category: _category,
          freeOnly: _freeOnly,
          onCategory: (value) => setState(() => _category = value),
          onFreeOnly: (value) => setState(() => _freeOnly = value),
        ),
        const SizedBox(height: AppSpacing.section),
        if (found.isEmpty) Text(labels.noResults),
        for (final place in found)
          PlaceCard(
            key: ValueKey(place.id),
            place: place,
            selected: widget.trip.contains(place.id),
            onToggle: () => widget.trip.toggle(place.id),
            onOpen: () => Navigator.pushNamed(
              context,
              AppRouter.place,
              arguments: (place, widget.trip),
            ),
          ),
      ],
    );
  }
}
