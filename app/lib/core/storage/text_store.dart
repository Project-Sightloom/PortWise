import 'package:shared_preferences/shared_preferences.dart';

/// One piece of text kept on the device, such as a JSON document.
abstract interface class TextStore {
  Future<String?> read();
  Future<void> write(String text);
}

class PreferencesTextStore implements TextStore {
  PreferencesTextStore(this.key);

  final String key;
  late final _preferences = SharedPreferencesAsync();

  @override
  Future<String?> read() => _preferences.getString(key);

  @override
  Future<void> write(String text) => _preferences.setString(key, text);
}
