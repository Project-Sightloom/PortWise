import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/data_credit.dart';
import '../../../shared/widgets/data_missing.dart';
import '../../../shared/widgets/live_builder.dart';
import '../../ports/domain/port.dart';
import '../data/weather_data.dart';
import '../domain/forecast_time.dart';
import '../domain/sea_hour.dart';
import '../domain/weather_area.dart';
import 'weather_labels.dart';

/// Waves, swell and current in the open sea near a port. Never the harbour.
class SeaSection extends StatelessWidget {
  const SeaSection({
    super.key,
    required this.port,
    required this.clock,
    this.data,
  });

  final Port port;
  final DateTime Function() clock;
  final SeaData? data;

  @override
  Widget build(BuildContext context) => LiveBuilder<WeatherArea, List<SeaHour>>(
    data: data ?? seaData,
    query: portArea(port),
    builder: _sea,
  );

  Widget _sea(
    BuildContext context,
    LiveState<List<SeaHour>> state,
    VoidCallback refresh,
  ) {
    final labels = AppLocalizations.of(context);
    final reading = state.reading;
    final now = clock();
    final hours = spanOf(
      reading?.value ?? const <SeaHour>[],
      (hour) => hour.at,
      from: now,
      until: now.add(const Duration(hours: 24)),
    );
    final none = reading != null && reading.value.isEmpty;
    if (hours.isEmpty && !none) {
      return DataMissing(
        title: labels.seaTitle,
        state: state.busy ? state : const LiveState(failed: true),
        onRetry: refresh,
      );
    }
    String metres(double value) => value.toStringAsFixed(1);
    final current = hours.firstOrNull;
    final highest = hours
        .map((hour) => hour.wave)
        .nonNulls
        .fold<double>(0, math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            labels.seaTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        if (current == null)
          Text(labels.seaNone)
        else ...[
          if (current.wave case final wave?)
            Text(
              [
                labels.seaWave(metres(wave)),
                if (current.waveFrom case final from?)
                  labels.seaFrom(compassLabel(labels, from)),
                if (current.wavePeriod case final period?)
                  labels.seaPeriod('${period.round()}'),
              ].join(' · '),
            ),
          Text(labels.seaHighest(metres(highest))),
          if (current.swell case final swell?)
            Text(
              [
                labels.seaSwell(metres(swell)),
                if (current.swellPeriod case final period?)
                  labels.seaPeriod('${period.round()}'),
              ].join(' · '),
            ),
          if (current.current case final speed?)
            Text(labels.seaCurrent(speed.toStringAsFixed(1))),
          if (current.water case final water?)
            Text(labels.seaWater(degrees(water))),
          const SizedBox(height: AppSpacing.small),
          Text(labels.seaNote),
        ],
        DataCredit(
          reading: reading!,
          stale: state.stale,
          busy: state.busy,
          onRefresh: refresh,
        ),
      ],
    );
  }
}
