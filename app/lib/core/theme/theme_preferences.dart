import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemePreferences {
  // Delay plugin initialisation so a storage failure cannot block the app.
  late final _preferences = SharedPreferencesAsync();
  static const _key = 'appearance.theme';
  static const _limit = Duration(seconds: 2);

  static ThemeMode decode(String? value) => ThemeMode.values.firstWhere(
    (mode) => mode.name == value,
    orElse: () => ThemeMode.system,
  );

  Future<ThemeMode> read() async {
    try {
      return decode(await _preferences.getString(_key).timeout(_limit));
    } on TypeError {
      // A previous or corrupt value might have a different storage type.
      return ThemeMode.system;
    } on StateError {
      return ThemeMode.system;
    } on Exception {
      return ThemeMode.system;
    }
  }

  Future<void> write(ThemeMode mode) async {
    try {
      await _preferences.setString(_key, mode.name).timeout(_limit);
    } on StateError {
      throw Exception('Appearance storage unavailable');
    }
  }
}
