import 'dart:math' as math;

import 'hour_weather.dart';
import 'sky.dart';

/// Gale force, 8 on the Beaufort scale, in knots.
const galeKnots = 34;

/// The extremes of several hours.
class WeatherSummary {
  const WeatherSummary({
    required this.low,
    required this.high,
    required this.sky,
    required this.rainChance,
    required this.strongest,
  });

  /// Null when there are no hours to sum up.
  static WeatherSummary? of(Iterable<HourWeather> hours) {
    if (hours.isEmpty) return null;
    double? top(Iterable<double?> values) =>
        values.nonNulls.fold(null, (a, b) => a == null ? b : math.max(a, b));
    final temperatures = hours.map((hour) => hour.temperature);
    return WeatherSummary(
      low: temperatures.reduce(math.min),
      high: temperatures.reduce(math.max),
      sky: hours
          .map((hour) => hour.sky)
          .reduce((a, b) => a.index > b.index ? a : b),
      rainChance: top(hours.map((hour) => hour.rainChance)),
      strongest: top(hours.expand((hour) => [hour.wind, hour.gust])),
    );
  }

  final double low;
  final double high;

  /// The worst of the hours.
  final Sky sky;
  final double? rainChance;

  /// The strongest wind or gust, in knots.
  final double? strongest;

  bool get thunder => sky == Sky.thunder;
  bool get gale => (strongest ?? 0) >= galeKnots;
}
