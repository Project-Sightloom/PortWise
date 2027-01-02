import 'package:latlong2/latlong.dart';

import '../../explore/domain/place.dart';
import 'expense.dart';
import 'trip_stop.dart';

/// The id used for the person holding the phone.
const me = 'me';

/// One trip ashore. The route is not stored: it is worked out from this.
class Trip {
  const Trip({
    required this.id,
    required this.ship,
    required this.allAboard,
    required this.stops,
    this.mode = TravelMode.taxi,
    this.bufferMinutes = 60,
    this.portOffset = Duration.zero,
    this.portOffsetKnown = true,
    this.visited = const [],
    this.skipped = const {},
    this.from,
    this.people = const [me],
    this.budgetMinor,
    this.budgetCurrency = 'INR',
    this.expenses = const [],
    this.paused = false,
    this.returning = false,
    this.remind = false,
    this.endedAt,
  });

  factory Trip.fromJson(Map<String, Object?> json) {
    List<Object?> list(String key) => json[key]! as List<Object?>;
    return Trip(
      id: json['id']! as String,
      ship: _point(json['ship'])!,
      allAboard: DateTime.parse(json['allAboard']! as String).toUtc(),
      stops: [
        for (final stop in list('stops'))
          TripStop.fromJson((stop! as Map).cast()),
      ],
      mode: TravelMode.values.byName(json['mode']! as String),
      bufferMinutes: json['buffer']! as int,
      portOffset: Duration(minutes: json['portOffset']! as int),
      portOffsetKnown: json['portOffsetKnown'] == true,
      visited: list('visited').cast<String>(),
      skipped: list('skipped').cast<String>().toSet(),
      from: _point(json['from']),
      people: list('people').cast<String>(),
      budgetMinor: json['budget'] as int?,
      budgetCurrency: json['budgetCurrency']! as String,
      expenses: [
        for (final expense in list('expenses'))
          Expense.fromJson((expense! as Map).cast()),
      ],
      paused: json['paused'] == true,
      returning: json['returning'] == true,
      remind: json['remind'] == true,
      endedAt: switch (json['endedAt']) {
        final String text => DateTime.parse(text),
        _ => null,
      },
    );
  }

  final String id;

  /// Where the trip starts and must end: the ship or the port gate.
  final LatLng ship;

  /// The deadline as an instant in UTC.
  final DateTime allAboard;
  final List<TripStop> stops;
  final TravelMode mode;
  final int bufferMinutes;
  final Duration portOffset;

  /// False when no stop said its time zone and the phone's was used.
  final bool portOffsetKnown;

  /// Ids of visited stops, in the order they were visited.
  final List<String> visited;
  final Set<String> skipped;

  /// A position the user confirmed after starting, if any.
  final LatLng? from;
  final List<String> people;

  /// Per person. Null means no budget was set.
  final int? budgetMinor;
  final String budgetCurrency;
  final List<Expense> expenses;
  final bool paused;
  final bool returning;
  final DateTime? endedAt;

  /// Whether return reminders were asked for.
  final bool remind;

  List<TripStop> get remaining => [
    for (final stop in stops)
      if (!visited.contains(stop.id) && !skipped.contains(stop.id)) stop,
  ];

  /// Where the next leg starts: a confirmed position, else the last stop
  /// visited, else the ship.
  LatLng get position {
    if (from case final point?) return point;
    for (final id in visited.reversed) {
      for (final stop in stops) {
        if (stop.id != id) continue;
        if ((stop.latitude, stop.longitude) case (final lat?, final lng?)) {
          return LatLng(lat, lng);
        }
      }
    }
    return ship;
  }

  Trip copyWith({
    List<TripStop>? stops,
    TravelMode? mode,
    List<String>? visited,
    Set<String>? skipped,
    LatLng? from,
    bool clearFrom = false,
    List<Expense>? expenses,
    bool? paused,
    bool? returning,
    bool? remind,
    DateTime? endedAt,
  }) => Trip(
    id: id,
    ship: ship,
    allAboard: allAboard,
    stops: stops ?? this.stops,
    mode: mode ?? this.mode,
    bufferMinutes: bufferMinutes,
    portOffset: portOffset,
    portOffsetKnown: portOffsetKnown,
    visited: visited ?? this.visited,
    skipped: skipped ?? this.skipped,
    from: clearFrom ? null : from ?? this.from,
    people: people,
    budgetMinor: budgetMinor,
    budgetCurrency: budgetCurrency,
    expenses: expenses ?? this.expenses,
    paused: paused ?? this.paused,
    returning: returning ?? this.returning,
    remind: remind ?? this.remind,
    endedAt: endedAt ?? this.endedAt,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'ship': [ship.latitude, ship.longitude],
    'allAboard': allAboard.toIso8601String(),
    'stops': [for (final stop in stops) stop.toJson()],
    'mode': mode.name,
    'buffer': bufferMinutes,
    'portOffset': portOffset.inMinutes,
    'portOffsetKnown': portOffsetKnown,
    'visited': visited,
    'skipped': skipped.toList(),
    'from': switch (from) {
      final point? => [point.latitude, point.longitude],
      null => null,
    },
    'people': people,
    'budget': budgetMinor,
    'budgetCurrency': budgetCurrency,
    'expenses': [for (final expense in expenses) expense.toJson()],
    'paused': paused,
    'returning': returning,
    'remind': remind,
    'endedAt': endedAt?.toUtc().toIso8601String(),
  };

  static LatLng? _point(Object? json) => json is List
      ? LatLng((json[0] as num).toDouble(), (json[1] as num).toDouble())
      : null;
}
