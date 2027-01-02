import 'package:timezone/data/latest_all.dart';
import 'package:timezone/timezone.dart';

bool _ready = false;

/// The difference from UTC in [zone] at [instant], with daylight saving. Null
/// if the zone is not in the bundled time zone data.
Duration? zoneOffset(String zone, DateTime instant) {
  if (!_ready) {
    initializeTimeZones();
    _ready = true;
  }
  try {
    return getLocation(zone).timeZone(instant.millisecondsSinceEpoch).offset;
  } on LocationNotFoundException {
    return null;
  }
}
