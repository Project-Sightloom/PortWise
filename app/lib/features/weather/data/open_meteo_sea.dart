import '../../../core/net/fetch_json.dart';
import '../domain/sea_hour.dart';
import '../domain/weather_area.dart';
import 'number.dart';

const _kilometresPerNauticalMile = 1.852;

/// Open-Meteo's wave and current models, on the same terms as its forecast.
/// Empty when the nearest point of the model has no sea.
Future<List<SeaHour>> openMeteoSea(
  WeatherArea area, {
  JsonFetch fetch = fetchJson,
}) async => parseOpenMeteoSea(
  await fetch(
    Uri.https('marine-api.open-meteo.com', '/v1/marine', {
      'latitude': '${area.latitude}',
      'longitude': '${area.longitude}',
      'hourly':
          'wave_height,wave_direction,wave_period,swell_wave_height,'
          'swell_wave_period,sea_surface_temperature,ocean_current_velocity',
      'timeformat': 'unixtime',
      'forecast_days': '7',
      'cell_selection': 'sea',
    }),
  ),
);

List<SeaHour> parseOpenMeteoSea(Object? json) {
  if (json case {'hourly': final Map<String, Object?> hourly}
      when hourly['time'] is List) {
    double? cell(String name, int index) => switch (hourly[name]) {
      final List<Object?> column when index < column.length => numberFrom(
        column[index],
      ),
      _ => null,
    };
    return [
      for (final (index, time) in (hourly['time']! as List<Object?>).indexed)
        if (time is int && cell('wave_height', index) != null)
          SeaHour(
            at: DateTime.fromMillisecondsSinceEpoch(time * 1000, isUtc: true),
            wave: cell('wave_height', index),
            waveFrom: cell('wave_direction', index),
            wavePeriod: cell('wave_period', index),
            swell: cell('swell_wave_height', index),
            swellPeriod: cell('swell_wave_period', index),
            water: cell('sea_surface_temperature', index),
            // Sent in kilometres an hour.
            current: switch (cell('ocean_current_velocity', index)) {
              final speed? => speed / _kilometresPerNauticalMile,
              null => null,
            },
          ),
    ];
  }
  throw const FormatException('No sea data');
}
