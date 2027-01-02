import '../../../core/data/live_data.dart';
import '../../../core/storage/text_store.dart';
import '../domain/hour_weather.dart';
import '../domain/sea_hour.dart';
import '../domain/weather_area.dart';
import 'met_norway_forecast.dart';
import 'open_meteo_forecast.dart';
import 'open_meteo_sea.dart';

typedef ForecastData = LiveData<WeatherArea, List<HourWeather>>;
typedef SeaData = LiveData<WeatherArea, List<SeaHour>>;

const _openMeteo = 'Weather data by Open-Meteo.com (CC BY 4.0)';
const _openMeteoLink = 'https://open-meteo.com/en/licence';

/// Shared by all screens, so they never ask twice at once. MET Norway asks for
/// at least half an hour between requests.
final forecastData = ForecastData(
  store: PreferencesTextStore('weather.forecast'),
  maxAge: const Duration(minutes: 35),
  sources: [
    DataSource(
      name: _openMeteo,
      link: _openMeteoLink,
      fetch: openMeteoForecast,
    ),
    DataSource(
      name: 'Data from MET Norway (CC BY 4.0)',
      link: 'https://api.met.no/doc/License',
      fetch: metNorwayForecast,
    ),
  ],
  keyOf: _key,
  encode: (hours) => [for (final hour in hours) hour.toJson()],
  decode: (json) => [
    for (final hour in json! as List<Object?>)
      HourWeather.fromJson(hour! as List<Object?>),
  ],
);

/// No second free worldwide source is known for the sea.
final seaData = SeaData(
  store: PreferencesTextStore('weather.sea'),
  maxAge: const Duration(minutes: 35),
  sources: [
    DataSource(name: _openMeteo, link: _openMeteoLink, fetch: openMeteoSea),
  ],
  keyOf: _key,
  encode: (hours) => [for (final hour in hours) hour.toJson()],
  decode: (json) => [
    for (final hour in json! as List<Object?>)
      SeaHour.fromJson(hour! as List<Object?>),
  ],
);

String _key(WeatherArea area) => '${area.latitude},${area.longitude}';
