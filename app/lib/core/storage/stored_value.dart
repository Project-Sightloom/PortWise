import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'text_store.dart';

/// A value shown on screen and kept on the device as JSON. If what is stored
/// cannot be read, [failed] is set and nothing is written over it.
abstract class StoredValue<T> extends ChangeNotifier {
  StoredValue(this._store, this._value) {
    unawaited(load());
  }

  final TextStore _store;
  T _value;
  bool _loading = true;
  bool _failed = false;
  bool _disposed = false;

  T get value => _value;
  bool get loading => _loading;
  bool get failed => _failed;

  @protected
  T decode(Object? json);

  @protected
  Object? encode(T value);

  Future<void> load() async {
    _loading = true;
    _failed = false;
    _notify();
    try {
      final text = await _store.read();
      if (text != null) _value = decode(jsonDecode(text));
    } catch (_) {
      _failed = true;
    }
    _loading = false;
    _notify();
  }

  /// Changes are refused until loading has succeeded.
  @protected
  void update(T value) {
    if (_loading || _failed) return;
    _value = value;
    _notify();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      await _store.write(jsonEncode(encode(_value)));
    } catch (_) {
      // The change still shows until the app closes.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
