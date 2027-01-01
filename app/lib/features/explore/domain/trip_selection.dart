import 'package:flutter/foundation.dart';

/// Places picked for the trip, kept while the app is open.
class TripSelection extends ChangeNotifier {
  final Set<String> _ids = {};

  int get count => _ids.length;

  bool contains(String id) => _ids.contains(id);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }

  void clear() {
    _ids.clear();
    notifyListeners();
  }
}
