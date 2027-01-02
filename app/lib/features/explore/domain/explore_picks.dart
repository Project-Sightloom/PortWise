import 'package:flutter/foundation.dart';

import 'place_list.dart';

/// The user's two lists, shared by every Explore screen.
class ExplorePicks {
  ExplorePicks({PlaceList? trip, PlaceList? saved})
    : trip = trip ?? PlaceList(),
      saved = saved ?? PlaceList();

  final PlaceList trip;
  final PlaceList saved;

  /// Notifies when either list changes.
  late final Listenable changes = Listenable.merge([trip, saved]);

  void dispose() {
    trip.dispose();
    saved.dispose();
  }
}
