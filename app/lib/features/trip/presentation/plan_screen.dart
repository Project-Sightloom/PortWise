import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../explore/data/place_loader.dart';
import '../../explore/data/sample_places.dart';
import '../../explore/domain/explore_picks.dart';
import '../../explore/domain/place.dart';
import '../../ports/presentation/port_scope.dart';
import 'active_trip_view.dart';
import 'past_trip_tile.dart';
import 'trip_controller.dart';

/// The Plan Trip tab: the active trip, or a new one and past trips.
class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.controller,
    required this.picks,
    this.load = loadPlacesDirectory,
    this.allowSample = false,
  });

  final TripController controller;
  final ExplorePicks picks;
  final PlaceLoader load;
  final bool allowSample;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  List<Place> _places = const [];
  bool _loadingPlaces = true;
  bool _placesFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loadingPlaces) {
      setState(() {
        _loadingPlaces = true;
        _placesFailed = false;
      });
    }
    var places = const <Place>[];
    try {
      places = await widget.load();
    } catch (_) {
      _placesFailed = true;
    }
    if (!mounted) return;
    setState(() {
      _loadingPlaces = false;
      _places = [...places, if (widget.allowSample) ...samplePlaces];
    });
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final controller = widget.controller;
    return Scaffold(
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ReadingBody(
          title: labels.navPlan,
          deck: true,
          child: _body(labels),
        ),
      ),
    );
  }

  Widget _body(AppLocalizations labels) {
    final controller = widget.controller;
    if (controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.failed) {
      return StatusPanel(
        icon: const Icon(Icons.error_outline),
        title: labels.tripLoadFailed,
        liveRegion: true,
        action: TextButton(
          onPressed: controller.load,
          child: Text(labels.retry),
        ),
      );
    }
    final trip = controller.active;
    final port = PortScope.of(context);
    final places = placesForPort(_places, port?.value?.code);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_placesFailed)
          StatusPanel(
            icon: const Icon(Icons.info_outline),
            title: labels.placesFailed,
            action: TextButton(onPressed: _load, child: Text(labels.retry)),
          ),
        if (controller.saveFailed) Text(labels.tripSaveFailed),
        if (trip != null)
          ActiveTripView(
            key: ValueKey(trip.id),
            controller: controller,
            trip: trip,
            places: places,
          )
        else
          StatusPanel(
            icon: const Icon(Icons.event_note_outlined),
            title: labels.tripNone,
            message: labels.tripNoneMessage,
            action: FilledButton(
              onPressed: _loadingPlaces
                  ? null
                  : () => Navigator.pushNamed(
                      context,
                      AppRouter.tripSetup,
                      arguments: (controller, widget.picks, _places, port),
                    ),
              child: Text(labels.tripNew),
            ),
          ),
        if (controller.history.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.section),
          Semantics(
            header: true,
            child: Text(
              labels.tripHistory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final past in controller.history)
            PastTripTile(key: ValueKey(past.id), trip: past),
        ],
      ],
    );
  }
}
