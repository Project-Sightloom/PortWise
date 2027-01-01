/// The wall-clock time at a port. The result is UTC-typed so that the phone's
/// own zone and daylight saving rules never shift it again.
DateTime portLocalTime(DateTime now, Duration utcOffset) =>
    now.toUtc().add(utcOffset);

String formatUtcOffset(Duration offset) {
  final sign = offset.isNegative ? '-' : '+';
  final minutes = offset.inMinutes.abs();
  String two(int value) => value.toString().padLeft(2, '0');
  return 'UTC$sign${two(minutes ~/ 60)}:${two(minutes % 60)}';
}
