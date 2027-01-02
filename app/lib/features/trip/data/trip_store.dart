import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/trip.dart';

typedef SavedTrips = ({Trip? active, List<Trip> history});

abstract interface class TripStore {
  Future<SavedTrips> read();
  Future<void> write(SavedTrips trips);
}

/// Keeps trips and their expenses on the device.
class TripPreferences implements TripStore {
  static const _key = 'trip.saved';
  late final _preferences = SharedPreferencesAsync();

  @override
  Future<SavedTrips> read() async {
    final text = await _preferences.getString(_key);
    if (text == null) return (active: null, history: <Trip>[]);
    final json = jsonDecode(text) as Map<String, Object?>;
    return (
      active: switch (json['active']) {
        final Map<String, Object?> trip => Trip.fromJson(trip),
        _ => null,
      },
      history: [
        for (final trip in json['history']! as List<Object?>)
          Trip.fromJson((trip! as Map).cast()),
      ],
    );
  }

  @override
  Future<void> write(SavedTrips trips) => _preferences.setString(
    _key,
    jsonEncode({
      'active': trips.active?.toJson(),
      'history': [for (final trip in trips.history) trip.toJson()],
    }),
  );
}
