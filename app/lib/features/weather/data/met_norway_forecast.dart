import '../../../core/net/fetch_json.dart';
import '../domain/hour_weather.dart';
import '../domain/sky.dart';
import '../domain/weather_area.dart';
import 'number.dart';

const _knotsPerMetreSecond = 3600 / 1852;

/// MET Norway's worldwide forecast, free without a key
/// (api.met.no/doc/TermsOfService). Data is CC BY 4.0. Outside the Nordic
/// countries it has no gusts or chance of rain.
Future<List<HourWeather>> metNorwayForecast(
  WeatherArea area, {
  JsonFetch fetch = fetchJson,
}) async => parseMetNorway(
  await fetch(
    Uri.https('api.met.no', '/weatherapi/locationforecast/2.0/complete', {
      'lat': '${area.latitude}',
      'lon': '${area.longitude}',
    }),
  ),
);

List<HourWeather> parseMetNorway(Object? json) {
  if (json case {'properties': {'timeseries': final List<Object?> series}}) {
    final hours = [
      for (final entry in series)
        if (entry case {
          'time': final String time,
          'data': final Map<String, Object?> data,
        })
          ?_hour(time, data),
    ];
    if (hours.isNotEmpty) return hours;
  }
  throw const FormatException('No forecast');
}

HourWeather? _hour(String time, Map<String, Object?> data) {
  final at = DateTime.tryParse(time);
  final now = switch (data['instant']) {
    {'details': final Map<String, Object?> details} => details,
    _ => const <String, Object?>{},
  };
  final temperature = numberFrom(now['air_temperature']);
  if (at == null || temperature == null) return null;
  final next = data['next_1_hours'] ?? data['next_6_hours'];
  double? knots(String name) => switch (numberFrom(now[name])) {
    final speed? => speed * _knotsPerMetreSecond,
    null => null,
  };
  return HourWeather(
    at: at.toUtc(),
    temperature: temperature,
    feelsLike: numberFrom(now['apparent_air_temperature']),
    humidity: numberFrom(now['relative_humidity']),
    rainChance: switch (next) {
      {'details': {'probability_of_precipitation': final chance}} => numberFrom(
        chance,
      ),
      _ => null,
    },
    sky: switch (next) {
      {'summary': {'symbol_code': final String symbol}} => _sky(symbol),
      _ => Sky.unknown,
    },
    wind: knots('wind_speed'),
    gust: knots('wind_speed_of_gust'),
    windFrom: numberFrom(now['wind_from_direction']),
  );
}

/// Symbols look like "lightrainshowersandthunder_day".
Sky _sky(String symbol) => switch (symbol.split('_').first) {
  final name when name.contains('thunder') => Sky.thunder,
  final name when name.contains('snow') || name.contains('sleet') => Sky.snow,
  final name when name.contains('showers') => Sky.showers,
  final name when name.contains('rain') => Sky.rain,
  'fog' => Sky.fog,
  'clearsky' || 'fair' => Sky.clear,
  'partlycloudy' => Sky.partlyCloudy,
  'cloudy' => Sky.cloudy,
  _ => Sky.unknown,
};
