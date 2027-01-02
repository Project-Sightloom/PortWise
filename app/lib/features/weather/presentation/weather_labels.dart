import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/sky.dart';
import '../domain/weather_summary.dart';

String skyLabel(AppLocalizations labels, Sky sky) => switch (sky) {
  Sky.unknown => labels.notKnown,
  Sky.clear => labels.skyClear,
  Sky.partlyCloudy => labels.skyPartly,
  Sky.cloudy => labels.skyCloudy,
  Sky.fog => labels.skyFog,
  Sky.drizzle => labels.skyDrizzle,
  Sky.rain => labels.skyRain,
  Sky.showers => labels.skyShowers,
  Sky.snow => labels.skySnow,
  Sky.thunder => labels.skyThunder,
};

IconData skyIcon(Sky sky, {bool night = false}) => switch (sky) {
  Sky.unknown => Icons.help_outline,
  Sky.clear => night ? Icons.nightlight_outlined : Icons.wb_sunny_outlined,
  Sky.partlyCloudy => Icons.wb_cloudy_outlined,
  Sky.cloudy => Icons.cloud_outlined,
  Sky.fog => Icons.foggy,
  Sky.drizzle => Icons.grain,
  Sky.rain || Sky.showers => Icons.water_drop_outlined,
  Sky.snow => Icons.ac_unit,
  Sky.thunder => Icons.thunderstorm_outlined,
};

String degrees(double celsius) => '${celsius.round()}°';

String rangeLabel(AppLocalizations labels, WeatherSummary summary) =>
    labels.wxRange(degrees(summary.low), degrees(summary.high));

/// One of the eight points of the compass.
String compassLabel(AppLocalizations labels, double from) =>
    labels.wxCompass.split(',')[(from / 45).round() % 8];

String windLabel(AppLocalizations labels, double wind, double? from) =>
    from == null
    ? labels.wxWind('${wind.round()}')
    : labels.wxWindFrom('${wind.round()}', compassLabel(labels, from));

/// What to be careful of, from the forecast itself.
List<String> warningsFor(AppLocalizations labels, WeatherSummary? summary) => [
  if (summary?.thunder ?? false) labels.wxWarnThunder,
  if (summary?.gale ?? false)
    labels.wxWarnGale('${summary!.strongest!.round()}'),
];
