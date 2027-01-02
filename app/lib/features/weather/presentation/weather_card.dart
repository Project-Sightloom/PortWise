import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/data_credit.dart';
import '../../../shared/widgets/data_missing.dart';
import '../../../shared/widgets/live_builder.dart';
import '../../ports/domain/port.dart';
import '../data/weather_data.dart';
import '../domain/forecast_time.dart';
import '../domain/hour_weather.dart';
import '../domain/weather_area.dart';
import '../domain/weather_summary.dart';
import 'weather_labels.dart';
import 'weather_warnings.dart';

/// The weather at the chosen port, for Home.
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.port,
    this.clock = DateTime.now,
    this.data,
  });

  final Port port;
  final DateTime Function() clock;
  final ForecastData? data;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return LiveBuilder<WeatherArea, List<HourWeather>>(
      data: data ?? forecastData,
      query: portArea(port),
      builder: (context, state, refresh) {
        final now = clock();
        final hours = spanOf(
          state.reading?.value ?? const <HourWeather>[],
          (hour) => hour.at,
          from: now,
          until: now.add(const Duration(hours: 24)),
        );
        // An old forecast that has run out says nothing about now.
        if (hours.isEmpty) {
          return DataMissing(
            title: labels.wxTitle,
            state: state.busy ? state : const LiveState(failed: true),
            onRetry: refresh,
          );
        }
        final current = hours.first;
        final day = WeatherSummary.of(hours);
        final text = Theme.of(context).textTheme;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(labels.wxTitle, style: text.titleSmall),
                ),
                const SizedBox(height: AppSpacing.small),
                Row(
                  children: [
                    ExcludeSemantics(child: Icon(skyIcon(current.sky))),
                    const SizedBox(width: AppSpacing.small),
                    Expanded(
                      child: Text(
                        '${degrees(current.temperature)} · '
                        '${skyLabel(labels, current.sky)}',
                        style: text.titleLarge,
                      ),
                    ),
                  ],
                ),
                if (current.wind case final wind?)
                  Text(windLabel(labels, wind, current.windFrom)),
                if (day!.rainChance case final chance?)
                  Text(labels.wxRain24('${chance.round()}')),
                WeatherWarnings(summary: day),
                TextButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRouter.weather,
                    arguments: port,
                  ),
                  child: Text(labels.wxMore),
                ),
                DataCredit(
                  reading: state.reading!,
                  stale: state.stale,
                  busy: state.busy,
                  onRefresh: refresh,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
