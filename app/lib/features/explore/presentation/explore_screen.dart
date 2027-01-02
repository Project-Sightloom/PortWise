import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/status_panel.dart';
import '../data/place_loader.dart';
import '../data/sample_places.dart';
import '../domain/explore_picks.dart';
import '../domain/place.dart';
import '../domain/place_query.dart';
import '../domain/search_places.dart';
import 'my_trip_bar.dart';
import 'place_card.dart';
import 'place_filters.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.picks,
    this.load = noVerifiedPlaces,
    this.allowSample = kDebugMode,
    this.clock = DateTime.now,
    this.onPlan,
  });

  final ExplorePicks picks;
  final PlaceLoader load;

  /// Whether the labelled test places can be previewed. Off in release builds.
  final bool allowSample;
  final DateTime Function() clock;

  /// Opens trip planning with the chosen places.
  final VoidCallback? onPlan;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  List<Place> _places = const [];
  PlaceQuery _query = const PlaceQuery();
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final places = await widget.load();
      if (!mounted) return;
      setState(() {
        _places = places;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _failed = false;
      _loading = true;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final trip = widget.picks.trip;
    return ListenableBuilder(
      listenable: widget.picks.changes,
      builder: (context, _) => Scaffold(
        body: ReadingBody(
          title: labels.navExplore,
          actions: const [SosButton()],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.translate),
                icon: const Icon(Icons.translate),
                label: Text(labels.trTitle),
              ),
              const SizedBox(height: AppSpacing.section),
              _body(labels),
            ],
          ),
        ),
        bottomNavigationBar: trip.count == 0
            ? null
            : MyTripBar(
                count: trip.count,
                onClear: trip.clear,
                onPlan: widget.onPlan,
              ),
      ),
    );
  }

  Widget _body(AppLocalizations labels) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return StatusPanel(
        icon: const Icon(Icons.error_outline),
        title: labels.placesFailed,
        liveRegion: true,
        action: TextButton(onPressed: _retry, child: Text(labels.retry)),
      );
    }
    if (_places.isEmpty) {
      return StatusPanel(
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
    }
    return _results(labels);
  }

  Widget _results(AppLocalizations labels) {
    final found = searchPlaces(
      _places,
      _query,
      now: widget.clock(),
      saved: widget.picks.saved.ids,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_places.any((place) => place.sample)) ...[
          Text(labels.sampleNotice),
          const SizedBox(height: AppSpacing.section),
        ],
        OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(
            context,
            AppRouter.map,
            arguments: (found, widget.picks),
          ),
          icon: const Icon(Icons.map_outlined),
          label: Text(labels.showMap),
        ),
        if (!kIsWeb)
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(
              context,
              AppRouter.ar,
              arguments: (found, widget.picks),
            ),
            icon: const Icon(Icons.view_in_ar_outlined),
            label: Text(labels.arTitle),
          ),
        const SizedBox(height: AppSpacing.section),
        TextField(
          decoration: InputDecoration(
            labelText: labels.exploreSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) => setState(
            () =>
                _query = _query.browse(text: value, category: _query.category),
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        PlaceFilters(
          query: _query,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.section),
        if (found.isEmpty) Text(labels.noResults),
        for (final place in found)
          PlaceCard(
            key: ValueKey(place.id),
            place: place,
            selected: widget.picks.trip.contains(place.id),
            onToggle: () => widget.picks.trip.toggle(place.id),
            onOpen: () => Navigator.pushNamed(
              context,
              AppRouter.place,
              arguments: (place, widget.picks),
            ),
          ),
      ],
    );
  }
}
