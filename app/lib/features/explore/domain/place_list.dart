import 'dart:async';

import 'package:flutter/foundation.dart';

/// Where a list of place ids is kept between app starts.
abstract interface class PlaceIdStore {
  Future<Set<String>> read();
  Future<void> write(Set<String> ids);
}

/// A user's list of places, such as My Trip or Saved.
class PlaceList extends ChangeNotifier {
  PlaceList([this._store]) {
    unawaited(_restore());
  }

  final PlaceIdStore? _store;
  final Set<String> _ids = {};
  bool _changed = false;
  bool _disposed = false;

  int get count => _ids.length;

  Set<String> get ids => Set.unmodifiable(_ids);

  bool contains(String id) => _ids.contains(id);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    _commit();
  }

  void clear() {
    _ids.clear();
    _commit();
  }

  void _commit() {
    _changed = true;
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _restore() async {
    try {
      final stored = await _store?.read();
      // A choice made while loading wins over the stored one.
      if (stored == null || _changed || _disposed) return;
      _ids.addAll(stored);
      notifyListeners();
    } catch (_) {
      // Unreadable storage: start with an empty list.
    }
  }

  Future<void> _persist() async {
    try {
      await _store?.write(Set.of(_ids));
    } catch (_) {
      // The list still works until the app closes.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
