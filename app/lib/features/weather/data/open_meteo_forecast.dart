import '../../../core/net/fetch_json.dart';
import '../domain/hour_weather.dart';
import '../domain/sky.dart';
import '../domain/weather_area.dart';
import 'number.dart';

/// Open-Meteo, free without a key for apps with no advertising or
/// subscriptions (open-meteo.com/en/terms). Data is CC BY 4.0.
Future<List<HourWeather>> openMeteoForecast(
  WeatherArea area, {
  JsonFetch fetch = fetchJson,
}) async => parseOpenMeteo(
  await fetch(
    Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${area.latitude}',
      'longitude': '${area.longitude}',
      'hourly':
          'temperature_2m,apparent_temperature,relative_humidity_2m,'
          'precipitation_probability,weather_code,wind_speed_10m,'
          'wind_gusts_10m,wind_direction_10m,visibility',
      'wind_speed_unit': 'kn',
      'timeformat': 'unixtime',
      'forecast_days': '9',
    }),
  ),
);

List<HourWeather> parseOpenMeteo(Object? json) {
  if (json case {'hourly': final Map<String, Object?> hourly}
      when hourly['time'] is List) {
    Object? cell(String name, int index) => switch (hourly[name]) {
      final List<Object?> column when index < column.length => column[index],
      _ => null,
    };
    final hours = [
      for (final (index, time) in (hourly['time']! as List<Object?>).indexed)
        if (numberFrom(cell('temperature_2m', index)) case final temperature?
            when time is int)
          HourWeather(
            at: DateTime.fromMillisecondsSinceEpoch(time * 1000, isUtc: true),
            temperature: temperature,
            feelsLike: numberFrom(cell('apparent_temperature', index)),
            humidity: numberFrom(cell('relative_humidity_2m', index)),
            rainChance: numberFrom(cell('precipitation_probability', index)),
            sky: _sky(cell('weather_code', index)),
            wind: numberFrom(cell('wind_speed_10m', index)),
            gust: numberFrom(cell('wind_gusts_10m', index)),
            windFrom: numberFrom(cell('wind_direction_10m', index)),
            visibility: numberFrom(cell('visibility', index)),
          ),
    ];
    if (hours.isNotEmpty) return hours;
  }
  throw const FormatException('No forecast');
}

/// WMO weather codes as Open-Meteo documents them.
Sky _sky(Object? code) => switch (code) {
  0 || 1 => Sky.clear,
  2 => Sky.partlyCloudy,
  3 => Sky.cloudy,
  45 || 48 => Sky.fog,
  51 || 53 || 55 || 56 || 57 => Sky.drizzle,
  61 || 63 || 65 || 66 || 67 => Sky.rain,
  71 || 73 || 75 || 77 || 85 || 86 => Sky.snow,
  80 || 81 || 82 => Sky.showers,
  95 || 96 || 99 => Sky.thunder,
  _ => Sky.unknown,
};
