import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/data_credit.dart';
import '../../../shared/widgets/live_builder.dart';
import '../data/weather_data.dart';
import '../domain/forecast_time.dart';
import '../domain/hour_weather.dart';
import '../domain/weather_area.dart';
import '../domain/weather_summary.dart';
import 'weather_labels.dart';
import 'weather_warnings.dart';

/// The weather from now until a deadline, for the trip in progress.
class TripWeather extends StatelessWidget {
  const TripWeather({
    super.key,
    required this.area,
    required this.now,
    required this.until,
    this.data,
  });

  final WeatherArea area;
  final DateTime now;
  final DateTime until;
  final ForecastData? data;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    // Nothing is left to plan for.
    if (!until.isAfter(now)) return const SizedBox.shrink();
    return LiveBuilder<WeatherArea, List<HourWeather>>(
      data: data ?? forecastData,
      query: area,
      builder: (context, state, refresh) {
        final summary = WeatherSummary.of(
          spanOf(
            state.reading?.value ?? const <HourWeather>[],
            (hour) => hour.at,
            from: now,
            until: until,
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.section),
            Semantics(
              header: true,
              child: Text(
                labels.wxTrip,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (summary == null) ...[
              Text(state.busy ? labels.dataLoading : labels.dataFailed),
              if (!state.busy)
                TextButton(onPressed: refresh, child: Text(labels.tryAgain)),
            ] else ...[
              Text(
                [
                  rangeLabel(labels, summary),
                  skyLabel(labels, summary.sky),
                  if (summary.rainChance case final chance?)
                    labels.wxRain('${chance.round()}'),
                ].join(' · '),
              ),
              WeatherWarnings(summary: summary),
              DataCredit(
                reading: state.reading!,
                stale: state.stale,
                busy: state.busy,
                onRefresh: refresh,
              ),
            ],
          ],
        );
      },
    );
  }
}
