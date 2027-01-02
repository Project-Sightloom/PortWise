import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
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
import 'place_labels.dart';
import 'places_map.dart';
import '../../ports/presentation/port_scope.dart';
import '../../ports/presentation/port_facts.dart';
import '../../ports/presentation/port_picker_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.picks,
    this.load = loadPlacesDirectory,
    this.allowSample = false,
    this.clock = DateTime.now,
    this.onPlan,
    this.visible = true,
  });

  final ExplorePicks picks;
  final bool visible;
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
  bool _map = true;
  String? _selected;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = PortScope.of(context)?.value?.code;
    if (code != _code) {
      _code = code;
      _query = const PlaceQuery();
      _selected = null;
    }
    if (!_started && (code != null || widget.load != loadPlacesDirectory)) {
      _started = true;
      _load();
    }
  }

  String? _code;
  bool _started = false;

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
    final port = PortScope.of(context);
    return ListenableBuilder(
      listenable: widget.picks.changes,
      builder: (context, _) => Scaffold(
        body: ReadingBody(
          title: labels.navExplore,
          deck: true,
          titleAction: port == null || port.value == null
              ? null
              : TextButton.icon(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRouter.port,
                    arguments: port,
                  ),
                  icon: const Icon(Icons.expand_more),
                  iconAlignment: IconAlignment.end,
                  label: Text(
                    port.value!.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
          child:
              port != null &&
                  port.value == null &&
                  widget.load == loadPlacesDirectory
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (port.failed)
                      TextButton(
                        onPressed: port.load,
                        child: Text(labels.retry),
                      )
                    else if (port.loading)
                      Text(labels.dataLoading)
                    else ...[
                      Text(labels.emptyPort),
                      const SizedBox(height: 12),
                      PortList(choice: port, limit: 6),
                    ],
                    TextButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRouter.translate),
                      icon: const Icon(Icons.translate),
                      label: Text(labels.trTitle),
                    ),
                  ],
                )
              : _body(labels),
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
    if (!_started) return _results(labels);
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
    final port = PortScope.of(context)?.value;
    final code = port?.code;
    final nearby = placesForPort(_places, code);
    final found = searchPlaces(
      nearby,
      _query,
      now: widget.clock(),
      saved: widget.picks.saved.ids,
    );
    final focus =
        found.where((p) => p.id == _selected).firstOrNull ?? found.firstOrNull;
    final portOnly =
        port != null && nearby.isEmpty && widget.load == loadPlacesDirectory;
    final showMap = portOnly || (_map && found.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (nearby.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: ValueKey(_code),
                  decoration: InputDecoration(
                    labelText: labels.exploreSearch,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(
                    () => _query = _query.browse(
                      text: value,
                      category: _query.category,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: showMap ? labels.viewList : labels.showMap,
                icon: Icon(
                  showMap ? Icons.view_list_outlined : Icons.map_outlined,
                ),
                onPressed: () => setState(() => _map = !_map),
              ),
            ],
          ),
          PlaceFilters(
            places: nearby,
            query: _query,
            categories: nearby.map((p) => p.category).toSet(),
            onChanged: (q) => setState(() => _query = q),
          ),
        ],
        if (showMap && widget.visible)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            child: SizedBox(
              height: (MediaQuery.sizeOf(context).height * .31).clamp(
                180.0,
                340.0,
              ),
              child: PlacesMap(
                port: portOnly ? port : null,
                key: ValueKey(
                  portOnly ? code : found.map((p) => p.id).join(','),
                ),
                places: found,
                trip: widget.picks.trip,
                onSelect: (p) => setState(() => _selected = p.id),
              ),
            ),
          ),
        if (portOnly) ...[
          Text(
            '${labels.wpiNearby} ${labels.mapNeedsInternet}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          PortFacts(port: port, expanded: true),
        ],
        if (focus != null && showMap)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            AppRouter.place,
                            arguments: (focus, widget.picks),
                          ),
                          child: Text(
                            focus.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: widget.picks.saved.contains(focus.id)
                            ? labels.unsavePlace
                            : labels.savePlace,
                        onPressed: () => widget.picks.saved.toggle(focus.id),
                        icon: Icon(
                          widget.picks.saved.contains(focus.id)
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                        ),
                      ),
                    ],
                  ),
                  if (focus.distanceKm case final km?)
                    Text(
                      '${categoryLabel(labels, focus.category)} · ${labels.distanceKm('$km')}',
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    onPressed: () => widget.picks.trip.toggle(focus.id),
                    icon: Icon(
                      widget.picks.trip.contains(focus.id)
                          ? Icons.check
                          : Icons.add,
                    ),
                    label: Text(
                      widget.picks.trip.contains(focus.id)
                          ? labels.removeFromTrip
                          : labels.addToTrip,
                    ),
                  ),
                ],
              ),
            ),
          ),
        Wrap(
          spacing: 4,
          children: [
            if (found.isNotEmpty)
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRouter.map,
                  arguments: (found, widget.picks),
                ),
                icon: const Icon(Icons.fullscreen),
                label: Text(labels.showMap),
              ),
            if (!kIsWeb && found.isNotEmpty)
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRouter.ar,
                  arguments: (found, widget.picks),
                ),
                icon: const Icon(Icons.view_in_ar_outlined),
                label: Text(labels.arTitle),
              ),
            TextButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.translate),
              icon: const Icon(Icons.translate),
              label: Text(labels.trTitle),
            ),
          ],
        ),
        if (nearby.isNotEmpty)
          Text(
            showMap
                ? '${labels.mapNeedsInternet} ${labels.guideSource}'
                : labels.guideSource,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (found.isEmpty && nearby.isNotEmpty) Text(labels.noResults),
        if (!showMap)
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
