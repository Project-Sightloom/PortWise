import 'dart:convert';

import '../../../core/storage/text_store.dart';

import '../domain/trip.dart';

typedef SavedTrips = ({Trip? active, List<Trip> history});

abstract interface class TripStore {
  Future<SavedTrips> read();
  Future<void> write(SavedTrips trips);
}

/// Keeps trips and their expenses on the device.
class TripPreferences implements TripStore {
  static const _key = 'trip.saved';
  TripPreferences({TextStore? store})
    : _store = store ?? PreferencesTextStore(_key);
  final TextStore _store;
  final _previews = <Object?>[];

  // Earlier debug builds let users start a trip made entirely of demo
  // stops. Keep it on disk. Never hide a real stop or an expense.
  Trip? _readTrip(Object? row) {
    if (row == null) return null;
    final trip = Trip.fromJson((row as Map).cast());
    if (trip.expenses.isEmpty &&
        trip.stops.isNotEmpty &&
        trip.stops.every((s) => s.sample)) {
      _previews.add(row);
      return null;
    }
    return trip;
  }

  @override
  Future<SavedTrips> read() async {
    final text = await _store.read();
    _previews.clear();
    if (text == null) return (active: null, history: <Trip>[]);
    final json = jsonDecode(text) as Map<String, Object?>;
    _previews.addAll((json['previews'] as List?) ?? const []);
    return (
      active: _readTrip(json['active']),
      history: (json['history']! as List).map(_readTrip).nonNulls.toList(),
    );
  }

  @override
  Future<void> write(SavedTrips trips) => _store.write(
    jsonEncode({
      if (_previews.isNotEmpty) 'previews': _previews,
      'active': trips.active?.toJson(),
      'history': [for (final trip in trips.history) trip.toJson()],
    }),
  );
}
