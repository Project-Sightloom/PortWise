import 'sky.dart';

/// The forecast for one hour, or for six later in a backup forecast. Null
/// means the source does not say.
class HourWeather {
  const HourWeather({
    required this.at,
    required this.temperature,
    required this.sky,
    this.feelsLike,
    this.humidity,
    this.rainChance,
    this.wind,
    this.gust,
    this.windFrom,
    this.visibility,
  });

  factory HourWeather.fromJson(List<Object?> json) => HourWeather(
    at: DateTime.fromMillisecondsSinceEpoch(json[0]! as int, isUtc: true),
    temperature: (json[1]! as num).toDouble(),
    sky: Sky.values.byName(json[2]! as String),
    feelsLike: (json[3] as num?)?.toDouble(),
    humidity: (json[4] as num?)?.toDouble(),
    rainChance: (json[5] as num?)?.toDouble(),
    wind: (json[6] as num?)?.toDouble(),
    gust: (json[7] as num?)?.toDouble(),
    windFrom: (json[8] as num?)?.toDouble(),
    visibility: (json[9] as num?)?.toDouble(),
  );

  /// UTC.
  final DateTime at;

  /// Degrees Celsius.
  final double temperature;
  final double? feelsLike;
  final Sky sky;

  /// Percent.
  final double? humidity;
  final double? rainChance;

  /// Knots.
  final double? wind;
  final double? gust;

  /// The direction the wind comes from, in degrees.
  final double? windFrom;

  /// Metres.
  final double? visibility;

  List<Object?> toJson() => [
    at.millisecondsSinceEpoch,
    temperature,
    sky.name,
    feelsLike,
    humidity,
    rainChance,
    wind,
    gust,
    windFrom,
    visibility,
  ];
}
