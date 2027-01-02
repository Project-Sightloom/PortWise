import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/section_card.dart';

import '../../../app/router.dart';
import '../../../core/storage/text_store.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../explore/data/user_location.dart';
import '../../explore/data/place_loader.dart';
import '../../explore/domain/explore_picks.dart';
import '../../explore/domain/place.dart';
import '../../explore/presentation/number_choice.dart';
import '../../explore/presentation/place_labels.dart';
import '../../ports/presentation/port_choice.dart';
import '../../../core/money/money.dart';
import '../domain/route_planner.dart';
import '../domain/trip.dart';
import '../domain/trip_stop.dart';
import '../domain/trip_suggester.dart';
import 'add_stop_sheet.dart';
import 'own_place.dart';
import 'route_plan_view.dart';
import 'trip_controller.dart';

/// Preferences for a new trip, with a live check that it gets back in time.
class TripSetupScreen extends StatefulWidget {
  const TripSetupScreen({
    super.key,
    required this.controller,
    required this.picks,
    required this.places,
    this.locate = findUserLocation,
    this.clock = DateTime.now,
    this.port,
  });

  final TripController controller;
  final ExplorePicks picks;
  final List<Place> places;
  final Future<LatLng?> Function() locate;
  final DateTime Function() clock;
  final PortChoice? port;

  @override
  State<TripSetupScreen> createState() => _TripSetupScreenState();
}

class _TripSetupScreenState extends State<TripSetupScreen> {
  late final _port =
      widget.port ?? PortChoice(PreferencesTextStore(PortChoice.key));

  /// Places the user marked on the map for this trip.
  final List<Place> _own = [];
  final Set<PlaceCategory> _interests = {};
  LatLng? _ship;
  bool _locating = false;
  bool _noLocation = false;
  int _day = 0;
  TimeOfDay? _time;

  /// Ship time minus port time, in minutes.
  int _shipAhead = 0;
  int? _buffer = 60;
  TravelMode _mode = TravelMode.taxi;
  String _budget = '';
  String _currency = 'INR';
  String _companions = '';
  bool _noSuggestion = false;

  List<Place> get _nearby => placesForPort(widget.places, _port.value?.code);
  List<TripStop> get _stops => [
    for (final place in widget.places)
      if (widget.picks.trip.contains(place.id)) TripStop.fromPlace(place),
    for (final place in _own) TripStop.fromPlace(place),
  ];

  @override
  void dispose() {
    if (widget.port == null) _port.dispose();
    super.dispose();
  }

  void _remove(String id) {
    if (_own.any((place) => place.id == id)) {
      setState(() => _own.removeWhere((place) => place.id == id));
    } else {
      widget.picks.trip.toggle(id);
    }
  }

  /// The trip as entered so far, or null until the ship and time are set.
  Trip? _draft(DateTime now) {
    final ship = _ship;
    final time = _time;
    if (ship == null || time == null) return null;
    final stops = _stops;
    final known = stops.map((stop) => stop.utcOffset).nonNulls.firstOrNull;
    // The stops say where this trip is; a port chosen earlier may be old.
    final port = known == null ? _port.value : null;
    final current = known ?? port?.offsetAt(now) ?? now.timeZoneOffset;
    final today = now.toUtc().add(current);
    final deadline = DateTime.utc(
      today.year,
      today.month,
      today.day + _day,
      time.hour,
      time.minute,
    );
    // The clocks may change between now and the deadline.
    final offset = port?.offsetAt(deadline.subtract(current)) ?? current;
    final allAboard = deadline
        .subtract(offset)
        .subtract(Duration(minutes: _shipAhead));
    final names = {
      for (final name in _companions.split(','))
        if (name.trim().isNotEmpty && name.trim() != me) name.trim(),
    };
    return Trip(
      id: '${now.microsecondsSinceEpoch}',
      ship: ship,
      allAboard: allAboard,
      stops: stops,
      mode: _mode,
      bufferMinutes: _buffer ?? 0,
      portOffset: offset,
      portOffsetKnown: known != null || port?.offsetAt(now) != null,
      people: [me, ...names],
      budgetMinor: parseAmount(_budget, _currency),
      budgetCurrency: _currency,
    );
  }

  Future<void> _useLocation() async {
    setState(() {
      _locating = true;
      _noLocation = false;
    });
    final point = await widget.locate();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _noLocation = point == null;
      _ship = point ?? _ship;
    });
  }

  void _pickOnMap() {
    Navigator.pushNamed(
      context,
      AppRouter.startMap,
      arguments: (
        (LatLng point) {
          if (mounted) setState(() => _ship = point);
        },
        _near,
      ),
    );
  }

  /// Centre the picker without ever setting a ship position from the directory.
  LatLng? get _near {
    if (_ship != null) return _ship;
    final stop = _stops
        .where((stop) => stop.latitude != null && stop.longitude != null)
        .firstOrNull;
    if (stop != null) return LatLng(stop.latitude!, stop.longitude!);
    final port = _port.value;
    return port == null ? null : LatLng(port.latitude, port.longitude);
  }

  void _suggest(Trip draft) {
    final chosen = suggestStops(
      draft,
      _nearby,
      now: widget.clock(),
      interests: _interests,
    );
    setState(() => _noSuggestion = chosen.isEmpty);
    for (final stop in chosen) {
      if (!widget.picks.trip.contains(stop.id)) {
        widget.picks.trip.toggle(stop.id);
      }
    }
  }

  void _start(Trip draft) {
    widget.controller.start(draft);
    widget.picks.trip.clear();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: labels.tripSetup,
        actions: const [SosButton()],
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.picks.trip, _port]),
          builder: (context, _) => _form(labels),
        ),
      ),
    );
  }

  Widget _form(AppLocalizations labels) {
    final nearby = _nearby;
    final theme = Theme.of(context);
    final now = widget.clock();
    final stops = _stops;
    final draft = _draft(now);
    final tooMany = stops.length > maxTripStops;
    final passed = draft != null && !draft.allAboard.isAfter(now.toUtc());
    final plan = draft == null || stops.isEmpty || tooMany || passed
        ? null
        : planRoute(draft, now: now);
    final badBudget =
        _budget.trim().isNotEmpty && parseAmount(_budget, _currency) == null;
    final priced = stops.map((stop) => stop.priceUsd).nonNulls;
    const gap = SizedBox(height: AppSpacing.section);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: labels.tripShip,
          icon: Icons.anchor,
          children: [
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.small,
              children: [
                OutlinedButton.icon(
                  onPressed: _locating ? null : _useLocation,
                  icon: const Icon(Icons.my_location),
                  label: Text(labels.tripUseLocation),
                ),
                OutlinedButton.icon(
                  onPressed: _pickOnMap,
                  icon: const Icon(Icons.map_outlined),
                  label: Text(labels.tripPickOnMap),
                ),
              ],
            ),
            if (_locating) const LinearProgressIndicator(),
            if (_noLocation) Text(labels.tripNoLocation),
            if (_ship != null) Text(labels.tripShipSet),
          ],
        ),
        SectionCard(
          title: labels.tripAllAboard,
          icon: Icons.schedule,
          children: [
            if (stops.every((stop) => stop.utcOffset == null)) ...[
              Text(switch (_port.value) {
                final port? when port.offsetAt(now) != null =>
                  labels.tripZoneFrom(port.name),
                _ => labels.tripZoneUnknown,
              }),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: _port.loading || _port.failed
                      ? null
                      : () => Navigator.pushNamed(
                          context,
                          AppRouter.port,
                          arguments: _port,
                        ),
                  child: Text(
                    _port.value == null ? labels.portChoose : labels.portChange,
                  ),
                ),
              ),
            ],
            Wrap(
              spacing: AppSpacing.small,
              children: [
                for (final (day, text) in [
                  labels.tripToday,
                  labels.tripTomorrow,
                  labels.tripInTwoDays,
                ].indexed)
                  ChoiceChip(
                    label: Text(text),
                    selected: _day == day,
                    onSelected: (_) => setState(() => _day = day),
                  ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0),
                );
                if (time != null && mounted) setState(() => _time = time);
              },
              icon: const Icon(Icons.schedule),
              label: Text(_time?.format(context) ?? labels.tripChooseTime),
            ),
            DropdownButtonFormField<int>(
              itemHeight: null,
              initialValue: _shipAhead,
              isExpanded: true,
              decoration: InputDecoration(labelText: labels.tripShipTime),
              items: [
                for (var minutes = -180; minutes <= 180; minutes += 30)
                  DropdownMenuItem(
                    value: minutes,
                    child: Text(
                      minutes == 0
                          ? labels.tripSameAsPort
                          : labels.tripMinutes(
                              minutes > 0 ? '+$minutes' : '$minutes',
                            ),
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _shipAhead = value ?? 0),
            ),
          ],
        ),
        SectionCard(
          title: labels.tripBuffer,
          icon: Icons.timer_outlined,
          children: [
            NumberChoice(
              value: _buffer,
              presets: const [30, 60, 90, 120],
              anyLabel: labels.tripMinutes('0'),
              presetLabel: (value) => labels.tripMinutes('$value'),
              customLabel: labels.tripCustomMinutes,
              onChanged: (value) => setState(() => _buffer = value),
            ),
          ],
        ),
        SectionCard(
          title: labels.tripTravelBy,
          icon: Icons.directions_outlined,
          children: [
            Wrap(
              spacing: AppSpacing.small,
              children: [
                for (final mode in TravelMode.values)
                  ChoiceChip(
                    label: Text(travelLabel(labels, mode)),
                    selected: _mode == mode,
                    onSelected: (_) => setState(() => _mode = mode),
                  ),
              ],
            ),
          ],
        ),
        SectionCard(
          children: [
            TextFormField(
              decoration: InputDecoration(
                labelText: labels.tripBudget,
                errorText: badBudget ? labels.tripBadAmount : null,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (value) => setState(() => _budget = value),
            ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              itemHeight: null,
              initialValue: _currency,
              decoration: InputDecoration(labelText: labels.tripCurrency),
              items: [
                for (final code in currencyDecimals.keys)
                  DropdownMenuItem(value: code, child: Text(code)),
              ],
              onChanged: (value) => setState(() => _currency = value ?? 'INR'),
            ),
            TextFormField(
              decoration: InputDecoration(labelText: labels.tripCompanions),
              maxLength: 200,
              onChanged: (value) => _companions = value,
            ),
          ],
        ),
        SectionCard(
          title: labels.tripStops,
          icon: Icons.pin_drop_outlined,
          children: [
            if (stops.isEmpty) Text(labels.tripNoStops),
            if (nearby.isNotEmpty)
              OutlinedButton.icon(
                icon: const Icon(Icons.add_location_outlined),
                label: Text(labels.addToTrip),
                onPressed: stops.length >= maxTripStops
                    ? null
                    : () async {
                        final place = await showModalBottomSheet<Place>(
                          context: context,
                          useSafeArea: true,
                          builder: (_) => AddStopSheet(
                            places: nearby
                                .where((p) => !widget.picks.trip.contains(p.id))
                                .toList(),
                          ),
                        );
                        if (mounted &&
                            place != null &&
                            !widget.picks.trip.contains(place.id)) {
                          widget.picks.trip.toggle(place.id);
                        }
                      },
              ),
            for (final stop in stops)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(stop.name),
                trailing: IconButton(
                  tooltip: labels.tripRemoveStop,
                  icon: const Icon(Icons.close),
                  onPressed: () => _remove(stop.id),
                ),
              ),
            OutlinedButton.icon(
              onPressed: tooMany || stops.length == maxTripStops
                  ? null
                  : () => addOwnPlace(
                      context,
                      near: _near,
                      onAdded: (place) {
                        if (mounted) setState(() => _own.add(place));
                      },
                    ),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(labels.tripOwnPlace),
            ),
            if (_own.isNotEmpty) Text(labels.tripOwnNote),
            if (priced.isNotEmpty)
              Text(
                labels.tripEntryEstimate(
                  '${priced.fold(0, (sum, price) => sum + price)}',
                ),
              ),
            if (stops.length > priced.length)
              Text(labels.tripEntryUnknown('${stops.length - priced.length}')),
            if (nearby.any(
              (p) =>
                  p.opensAt != null &&
                  p.closesAt != null &&
                  p.utcOffset != null,
            )) ...[
              gap,
              Text(labels.tripInterests),
              Wrap(
                spacing: AppSpacing.small,
                children: [
                  for (final category in PlaceCategory.values)
                    if (nearby.any((place) => place.category == category))
                      FilterChip(
                        label: Text(categoryLabel(labels, category)),
                        selected: _interests.contains(category),
                        onSelected: (on) => setState(
                          () => on
                              ? _interests.add(category)
                              : _interests.remove(category),
                        ),
                      ),
                ],
              ),
              TextButton.icon(
                onPressed: draft == null || passed
                    ? null
                    : () => _suggest(draft),
                icon: const Icon(Icons.auto_fix_high_outlined),
                label: Text(labels.tripSuggest),
              ),
            ],
          ],
        ),
        if (draft == null) Text(labels.tripSuggestNeeds),
        if (_noSuggestion) Text(labels.tripSuggestNone),
        if (tooMany) Text(labels.tripTooMany('$maxTripStops')),
        if (passed) Text(labels.tripPastDeadline),
        if (plan != null) ...[
          gap,
          Semantics(
            header: true,
            child: Text(labels.tripRoute, style: theme.textTheme.titleMedium),
          ),
          RoutePlanView(
            plan: plan,
            portOffset: draft!.portOffset,
            portOffsetKnown: draft.portOffsetKnown,
          ),
          if (!plan.feasible) Text(labels.tripNotFeasible),
        ],
        gap,
        FilledButton(
          onPressed: plan == null || !plan.feasible || badBudget
              ? null
              : () => _start(draft!),
          child: Text(labels.tripStart),
        ),
      ],
    );
  }
}
