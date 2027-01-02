import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/section_card.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/minute_ticker.dart';
import '../../explore/data/user_location.dart';
import '../../explore/domain/place.dart';
import '../../explore/presentation/place_labels.dart';
import '../../weather/domain/weather_area.dart';
import '../../weather/presentation/trip_weather.dart';
import '../data/reminder_scheduler.dart';
import '../domain/leave_by.dart';
import '../domain/route_planner.dart';
import '../domain/trip.dart';
import 'add_stop_sheet.dart';
import 'expenses_section.dart';
import 'own_place.dart';
import 'reminder_control.dart';
import 'route_plan_view.dart';
import 'trip_controller.dart';
import 'trip_labels.dart';

/// The trip in progress. The route is worked out again after every change.
class ActiveTripView extends StatefulWidget {
  const ActiveTripView({
    super.key,
    required this.controller,
    required this.trip,
    required this.places,
    this.locate = findUserLocation,
    this.clock = DateTime.now,
    this.scheduler,
  });

  final TripController controller;
  final Trip trip;
  final List<Place> places;
  final Future<LatLng?> Function() locate;
  final DateTime Function() clock;
  final ReminderScheduler? scheduler;

  @override
  State<ActiveTripView> createState() => _ActiveTripViewState();
}

class _ActiveTripViewState extends State<ActiveTripView> {
  bool _locating = false;
  bool _noLocation = false;
  late final _scheduler = widget.scheduler ?? PhoneReminderScheduler();

  Future<void> _recalculate() async {
    setState(() {
      _locating = true;
      _noLocation = false;
    });
    final point = await widget.locate();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _noLocation = point == null;
    });
    if (point != null) widget.controller.confirmPosition(point);
  }

  void _pickPosition() => Navigator.pushNamed(
    context,
    AppRouter.startMap,
    arguments: (widget.controller.confirmPosition, widget.trip.position),
  );

  Future<void> _addStop() async {
    final taken = widget.trip.stops.map((stop) => stop.id).toSet();
    final place = await showModalBottomSheet<Place>(
      context: context,
      showDragHandle: true,
      builder: (_) => AddStopSheet(
        places: [
          for (final place in widget.places)
            if (!taken.contains(place.id) && place.latitude != null) place,
        ],
      ),
    );
    if (place != null) widget.controller.add(place);
  }

  Future<void> _end(AppLocalizations labels) async {
    final confirmed = await confirmAction(
      context,
      question: labels.tripEndConfirm,
      action: labels.tripEnd,
    );
    if (!confirmed) return;
    await _scheduler.cancel();
    widget.controller.end(widget.clock());
  }

  @override
  Widget build(BuildContext context) => MinuteTicker(
    clock: widget.clock,
    builder: (context, now) => _content(context, now),
  );

  Widget _content(BuildContext context, DateTime now) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final trip = widget.trip;
    final controller = widget.controller;
    final plan = planRoute(trip, now: now);
    final done = trip.remaining.isEmpty;
    final full = trip.remaining.length >= maxTripStops;
    final late = plan.spareMinutes < 0;
    final next = plan.legs.firstOrNull;
    const gap = SizedBox(height: AppSpacing.section);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trip.stops.any((stop) => stop.sample)) Text(labels.sampleNotice),
        SectionCard(
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                late
                    ? labels.tripLateWarning
                    : trip.returning || done
                    ? labels.tripLeaveNow
                    : labels.tripNextStop(next?.stop.name ?? ''),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: late ? theme.colorScheme.error : null,
                ),
              ),
            ),
            Text(
              '${labels.tripAllAboard}: '
              '${portDate(context, trip.allAboard, trip.portOffset)} '
              '${portTime(context, trip.allAboard, trip.portOffset)}',
            ),
            Text(
              labels.tripLeaveBy(
                portTime(context, leaveBy(trip, plan), trip.portOffset),
              ),
            ),
            Text(
              labels.tripProgress(
                '${trip.visited.length}',
                '${trip.stops.length}',
              ),
            ),
            if (trip.paused) Text(labels.tripPaused),
            ReminderControl(
              on: trip.remind,
              departure: leaveBy(trip, plan),
              scheduler: _scheduler,
              onChanged: controller.setRemind,
              clock: widget.clock,
            ),
          ],
        ),
        TripWeather(area: tripArea(trip.ship), now: now, until: trip.allAboard),
        gap,
        Wrap(
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.small,
          children: [
            FilledButton.icon(
              onPressed: () => controller.setReturning(!trip.returning),
              icon: const Icon(Icons.anchor),
              label: Text(
                trip.returning ? labels.tripKeepGoing : labels.tripReturn,
              ),
            ),
            OutlinedButton(
              onPressed: () => controller.setPaused(!trip.paused),
              child: Text(trip.paused ? labels.tripResume : labels.tripPause),
            ),
            OutlinedButton(
              onPressed: full ? null : _addStop,
              child: Text(labels.tripAddStop),
            ),
            OutlinedButton(
              onPressed: full
                  ? null
                  : () => addOwnPlace(
                      context,
                      near: trip.position,
                      onAdded: controller.add,
                    ),
              child: Text(labels.tripOwnPlace),
            ),
            OutlinedButton(
              onPressed: _locating ? null : _recalculate,
              child: Text(labels.tripRecalculate),
            ),
            OutlinedButton(
              onPressed: _pickPosition,
              child: Text(labels.tripPickOnMap),
            ),
          ],
        ),
        if (_locating) const LinearProgressIndicator(),
        if (_noLocation) Text(labels.tripNoLocation),
        gap,
        Wrap(
          spacing: AppSpacing.small,
          children: [
            for (final mode in TravelMode.values)
              ChoiceChip(
                label: Text(travelLabel(labels, mode)),
                selected: trip.mode == mode,
                onSelected: (_) => controller.setMode(mode),
              ),
          ],
        ),
        gap,
        RoutePlanView(
          plan: plan,
          portOffset: trip.portOffset,
          portOffsetKnown: trip.portOffsetKnown,
          actions: trip.paused
              ? null
              : (leg) => Wrap(
                  spacing: AppSpacing.small,
                  children: [
                    TextButton(
                      onPressed: () => controller.visit(leg.stop.id),
                      child: Text(labels.tripVisited),
                    ),
                    TextButton(
                      onPressed: () => controller.skip(leg.stop.id),
                      child: Text(labels.tripSkip),
                    ),
                  ],
                ),
        ),
        for (final stop in trip.stops)
          if (trip.skipped.contains(stop.id))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(stop.name),
              subtitle: Text(labels.tripSkipped),
              trailing: TextButton(
                onPressed: full ? null : () => controller.restore(stop.id),
                child: Text(labels.tripRestore),
              ),
            ),
        gap,
        SectionCard(
          children: [
            ExpensesSection(trip: trip, onRemove: controller.removeExpense),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRouter.expense,
                arguments: controller,
              ),
              icon: const Icon(Icons.add),
              label: Text(labels.expAdd),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRouter.currency,
                arguments: ('USD', trip.budgetCurrency),
              ),
              child: Text(labels.curOpen),
            ),
          ],
        ),
        gap,
        TextButton(onPressed: () => _end(labels), child: Text(labels.tripEnd)),
      ],
    );
  }
}
