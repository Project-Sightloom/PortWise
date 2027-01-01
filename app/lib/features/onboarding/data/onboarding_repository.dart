import 'package:shared_preferences/shared_preferences.dart';

abstract interface class OnboardingRepository {
  Future<String?> read();
  Future<void> save(String value);
  Future<void> clear();
}

class LocalOnboardingRepository implements OnboardingRepository {
  static const _key = 'guest.onboarding';
  late final _storage = SharedPreferencesAsync();

  @override
  Future<String?> read() => _storage.getString(_key);

  @override
  Future<void> save(String value) => _storage.setString(_key, value);

  @override
  Future<void> clear() => _storage.remove(_key);
}
