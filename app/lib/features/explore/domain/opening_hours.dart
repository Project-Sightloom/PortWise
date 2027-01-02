import 'place.dart';

/// Whether [place] is open at [minute] of its own day. Null when unknown.
bool? isOpenAt(Place place, int minute) {
  final opens = place.opensAt;
  final closes = place.closesAt;
  if (opens == null || closes == null) return null;
  if (opens == closes) return true;
  // Closing before opening means it stays open past midnight.
  return opens < closes
      ? minute >= opens && minute < closes
      : minute >= opens || minute < closes;
}

/// Whether [place] is open at the instant [now]. Null when unknown.
bool? isOpenNow(Place place, DateTime now) {
  final offset = place.utcOffset;
  if (offset == null) return null;
  final local = now.toUtc().add(offset);
  return isOpenAt(place, local.hour * 60 + local.minute);
}
