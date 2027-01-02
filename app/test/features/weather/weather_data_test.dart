import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:navyrix/features/weather/data/met_norway_forecast.dart';
import 'package:navyrix/features/weather/data/open_meteo_forecast.dart';
import 'package:navyrix/features/weather/data/open_meteo_sea.dart';
import 'package:navyrix/features/weather/domain/forecast_time.dart';
import 'package:navyrix/features/weather/domain/hour_weather.dart';
import 'package:navyrix/features/weather/domain/sea_hour.dart';
import 'package:navyrix/features/weather/domain/sky.dart';
import 'package:navyrix/features/weather/domain/weather_area.dart';
import 'package:navyrix/features/weather/domain/weather_summary.dart';

void main() {
  HourWeather hour(
    int at, {
    double temperature = 20,
    Sky sky = Sky.clear,
    double? wind,
    double? gust,
  }) => HourWeather(
    at: DateTime.utc(2027, 1, 2, at),
    temperature: temperature,
    sky: sky,
    wind: wind,
    gust: gust,
  );

  test('reads Open-Meteo and skips hours without a temperature', () {
    final hours = parseOpenMeteo({
      'hourly': {
        'time': [1798848000, 1798851600],
        'temperature_2m': [28.4, null],
        'weather_code': [95, 0],
        'wind_speed_10m': [12, 10],
        'visibility': [null, 2000],
      },
    });
    expect(hours, hasLength(1));
    expect(hours.single.sky, Sky.thunder);
    expect(hours.single.wind, 12);
    expect(hours.single.visibility, isNull);
    expect(hours.single.gust, isNull);
  });

  test('reads MET Norway and turns metres a second into knots', () {
    final hours = parseMetNorway({
      'properties': {
        'timeseries': [
          {
            'time': '2027-01-02T12:00:00Z',
            'data': {
              'instant': {
                'details': {'air_temperature': 27.1, 'wind_speed': 10.0},
              },
              'next_1_hours': {
                'summary': {'symbol_code': 'lightrainshowersandthunder_day'},
                'details': {'precipitation_amount': 1.0},
              },
            },
          },
        ],
      },
    });
    expect(hours.single.at, DateTime.utc(2027, 1, 2, 12));
    expect(hours.single.wind, closeTo(19.44, 0.01));
    expect(hours.single.sky, Sky.thunder);
    expect(hours.single.rainChance, isNull);
  });

  test('refuses answers that are not forecasts', () {
    for (final json in [
      null,
      <Object?>[],
      <String, Object?>{'error': true},
    ]) {
      expect(() => parseOpenMeteo(json), throwsFormatException);
      expect(() => parseMetNorway(json), throwsFormatException);
      expect(() => parseOpenMeteoSea(json), throwsFormatException);
    }
  });

  test('a place without sea gives no sea hours', () {
    expect(
      parseOpenMeteoSea({
        'hourly': {
          'time': [1798848000],
          'wave_height': [null],
        },
      }),
      isEmpty,
    );
  });

  test('hours survive saving', () {
    final saved = HourWeather.fromJson(hour(5, wind: 7).toJson());
    expect(saved.at, DateTime.utc(2027, 1, 2, 5));
    expect(saved.wind, 7);
    expect(saved.gust, isNull);
    final sea = SeaHour.fromJson(
      SeaHour(at: DateTime.utc(2027), wave: 1.5).toJson(),
    );
    expect(sea.wave, 1.5);
    expect(sea.swell, isNull);
  });

  test('a span starts with the hour in progress', () {
    final hours = [for (var i = 0; i < 6; i++) hour(i)];
    final span = spanOf(
      hours,
      (hour) => hour.at,
      from: DateTime.utc(2027, 1, 2, 1, 30),
      until: DateTime.utc(2027, 1, 2, 4),
    );
    expect([for (final hour in span) hour.at.hour], [1, 2, 3]);
  });

  test('days follow port time', () {
    final days = daysOf(
      [for (var i = 0; i < 24; i++) hour(i)],
      (_) => const Duration(hours: 5, minutes: 30),
      DateTime.utc(2027, 1, 2),
    );
    expect([for (final day in days) day.date.day], [2, 3]);
  });

  test('a summary keeps the worst hour and warns of gales', () {
    final summary = WeatherSummary.of([
      hour(1, temperature: 18, sky: Sky.rain, wind: 20),
      hour(2, temperature: 25, wind: 22, gust: 34),
    ])!;
    expect((summary.low, summary.high), (18, 25));
    expect(summary.sky, Sky.rain);
    expect(summary.gale, isTrue);
    expect(summary.thunder, isFalse);
    expect(summary.rainChance, isNull);
    expect(WeatherSummary.of([]), isNull);
  });

  test('a trip never sends the exact position', () {
    // In Kochi harbour, so the port's own position is used.
    expect(tripArea(const LatLng(9.9612, 76.2543)), (
      latitude: 9.97,
      longitude: 76.23,
    ));
    expect(tripArea(const LatLng(-40.1234, -140.5678)), (
      latitude: -40.1,
      longitude: -140.6,
    ));
  });
}
