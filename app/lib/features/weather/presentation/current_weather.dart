import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/hour_weather.dart';
import 'weather_labels.dart';

/// The forecast for this hour. Values the source does not give are left out.
class CurrentWeather extends StatelessWidget {
  const CurrentWeather({super.key, required this.hour});

  final HourWeather hour;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(child: Icon(skyIcon(hour.sky), size: 40)),
              const SizedBox(width: AppSpacing.small),
              Text(degrees(hour.temperature), style: text.headlineMedium),
            ],
          ),
          Text(skyLabel(labels, hour.sky), style: text.titleMedium),
          if (hour.feelsLike case final value?)
            Text(labels.wxFeels(degrees(value))),
          if (hour.wind case final value?)
            Text(windLabel(labels, value, hour.windFrom)),
          if (hour.gust case final value?)
            Text(labels.wxGust('${value.round()}')),
          if (hour.rainChance case final value?)
            Text(labels.wxRain('${value.round()}')),
          if (hour.humidity case final value?)
            Text(labels.wxHumidity('${value.round()}')),
          if (hour.visibility case final value?)
            Text(
              labels.wxVisibility(
                value < 1000
                    ? (value / 1000).toStringAsFixed(1)
                    : '${(value / 1000).round()}',
              ),
            ),
        ],
      ),
    );
  }
}
