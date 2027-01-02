import 'hour_weather.dart';
import 'weather_summary.dart';

/// Entries from the one that covers [from] until [until].
List<T> spanOf<T>(
  List<T> entries,
  DateTime Function(T) at, {
  required DateTime from,
  required DateTime until,
}) => [
  for (final (index, entry) in entries.indexed)
    if (at(entry).isBefore(until) && _end(entries, index, at).isAfter(from))
      entry,
];

/// An entry holds until the next one starts. The last is taken to be as long
/// as the one before it.
DateTime _end<T>(List<T> entries, int index, DateTime Function(T) at) {
  final start = at(entries[index]);
  if (index + 1 < entries.length) return at(entries[index + 1]);
  final length = index == 0
      ? const Duration(hours: 1)
      : start.difference(at(entries[index - 1]));
  return start.add(length);
}

typedef DayWeather = ({DateTime date, WeatherSummary summary});

/// The next seven days in port time. [offsetAt] gives the difference from UTC.
List<DayWeather> daysOf(
  List<HourWeather> hours,
  Duration Function(DateTime instant) offsetAt,
  DateTime now,
) {
  final days = <DateTime, List<HourWeather>>{};
  for (final hour in spanOf(
    hours,
    (hour) => hour.at,
    from: now,
    until: now.add(const Duration(days: 8)),
  )) {
    final local = hour.at.add(offsetAt(hour.at));
    days
        .putIfAbsent(DateTime.utc(local.year, local.month, local.day), () => [])
        .add(hour);
  }
  return [
    for (final MapEntry(:key, :value) in days.entries.take(7))
      (date: key, summary: WeatherSummary.of(value)!),
  ];
}
