import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/theme_preferences.dart';

/// Deletes everything the app keeps on this device except the appearance
/// choice. Throws if any part of it could not be deleted.
Future<void> clearDeviceData() async {
  // The private details go first, in case a later step fails.
  await const FlutterSecureStorage().deleteAll();
  final preferences = SharedPreferencesAsync();
  final keys = await preferences.getKeys();
  await preferences.clear(allowList: keys.difference({ThemePreferences.key}));
}
