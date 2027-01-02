import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The SDK delivers session changes asynchronously. Keep writes and logout
/// in order, and never fall back to plain preferences on storage errors.
class SessionStorage extends LocalStorage {
  SessionStorage(String project) : _key = 'portwise.auth.$project';
  final String _key;
  static const _storage = FlutterSecureStorage();
  Future<void> _pending = Future.value();

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> accessToken() async {
    await _pending;
    return _storage.read(key: _key);
  }

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;

  Future<void> _queue(Future<void> Function() operation) {
    final next = _pending.then((_) => operation());
    _pending = next.catchError((Object _) {});
    return next;
  }

  @override
  Future<void> persistSession(String value) =>
      _queue(() => _storage.write(key: _key, value: value));

  @override
  Future<void> removePersistedSession() =>
      _queue(() => _storage.delete(key: _key));
}
