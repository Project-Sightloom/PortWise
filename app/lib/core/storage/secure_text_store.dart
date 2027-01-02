import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'text_store.dart';

/// Text kept encrypted on this phone only, for private details. It is never
/// uploaded or backed up.
class SecureTextStore implements TextStore {
  SecureTextStore(this.key);

  final String key;
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String text) => _storage.write(key: key, value: text);
}
