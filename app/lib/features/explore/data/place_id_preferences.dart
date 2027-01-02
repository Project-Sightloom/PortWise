import 'package:shared_preferences/shared_preferences.dart';

import '../domain/place_list.dart';

/// Keeps one list of place ids on the device.
class PlaceIdPreferences implements PlaceIdStore {
  PlaceIdPreferences(this.key);

  static const trip = 'explore.trip';
  static const saved = 'explore.saved';

  final String key;
  late final _preferences = SharedPreferencesAsync();

  @override
  Future<Set<String>> read() async =>
      (await _preferences.getStringList(key))?.toSet() ?? {};

  @override
  Future<void> write(Set<String> ids) =>
      _preferences.setStringList(key, ids.toList());
}
