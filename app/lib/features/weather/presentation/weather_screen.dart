import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/data_credit.dart';
import '../../../shared/widgets/data_missing.dart';
import '../../../shared/widgets/live_builder.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../ports/domain/port.dart';
import '../data/weather_data.dart';
import '../domain/forecast_time.dart';
import '../domain/hour_weather.dart';
import '../domain/weather_area.dart';
import '../domain/weather_summary.dart';
import 'current_weather.dart';
import 'day_list.dart';
import 'hour_strip.dart';
import 'sea_section.dart';
import 'weather_warnings.dart';

/// Hours, days and the sea for one port, in port time.
class WeatherScreen extends StatelessWidget {
  const WeatherScreen({
    super.key,
    required this.port,
    this.clock = DateTime.now,
    this.forecast,
    this.sea,
  });

  final Port port;
  final DateTime Function() clock;
  final ForecastData? forecast;
  final SeaData? sea;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    const gap = SizedBox(height: AppSpacing.screen);
    return Scaffold(
      body: ReadingBody(
        title: port.name,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LiveBuilder<WeatherArea, List<HourWeather>>(
              data: forecast ?? forecastData,
              query: portArea(port),
              builder: _forecast,
            ),
            gap,
            SeaSection(port: port, clock: clock, data: sea),
            gap,
            Text(labels.wxNote, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _forecast(
    BuildContext context,
    LiveState<List<HourWeather>> state,
    VoidCallback refresh,
  ) {
    final labels = AppLocalizations.of(context);
    final now = clock();
    Duration offsetAt(DateTime instant) =>
        port.offsetAt(instant) ?? Duration.zero;
    final all = state.reading?.value ?? const <HourWeather>[];
    final hours = spanOf(
      all,
      (hour) => hour.at,
      from: now,
      until: now.add(const Duration(hours: 24)),
    );
    if (hours.isEmpty) {
      return DataMissing(
        title: labels.wxTitle,
        state: state.busy ? state : const LiveState(failed: true),
        onRetry: refresh,
      );
    }
    const gap = SizedBox(height: AppSpacing.section);
    Widget heading(String text) => Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CurrentWeather(hour: hours.first),
        WeatherWarnings(summary: WeatherSummary.of(hours)),
        gap,
        heading(labels.wxNext24),
        HourStrip(hours: hours, offsetAt: offsetAt),
        gap,
        heading(labels.wxNextDays),
        DayList(days: daysOf(all, offsetAt, now)),
        DataCredit(
          reading: state.reading!,
          stale: state.stale,
          busy: state.busy,
          onRefresh: refresh,
        ),
      ],
    );
  }
}
