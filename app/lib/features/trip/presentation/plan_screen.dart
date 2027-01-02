import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../explore/data/place_loader.dart';
import '../../explore/data/sample_places.dart';
import '../../explore/domain/explore_picks.dart';
import '../../explore/domain/place.dart';
import 'active_trip_view.dart';
import 'past_trip_tile.dart';
import 'trip_controller.dart';

/// The Plan Trip tab: the active trip, or a new one and past trips.
class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.controller,
    required this.picks,
    this.load = noVerifiedPlaces,
    this.allowSample = kDebugMode,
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var places = const <Place>[];
    try {
      places = await widget.load();
    } catch (_) {
      // Saved trips work without the place list.
    }
    if (!mounted) return;
    setState(
      () => _places = [...places, if (widget.allowSample) ...samplePlaces],
    );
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
          actions: const [SosButton()],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.saveFailed) Text(labels.tripSaveFailed),
        if (trip != null)
          ActiveTripView(
            key: ValueKey(trip.id),
            controller: controller,
            trip: trip,
            places: _places,
          )
        else
          StatusPanel(
            icon: const Icon(Icons.event_note_outlined),
            title: labels.tripNone,
            message: labels.tripNoneMessage,
            action: FilledButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRouter.tripSetup,
                arguments: (controller, widget.picks, _places),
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
