import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/hour_weather.dart';
import 'weather_labels.dart';

/// Hours side by side, each at its port time.
class HourStrip extends StatelessWidget {
  const HourStrip({super.key, required this.hours, required this.offsetAt});

  final List<HourWeather> hours;
  final Duration Function(DateTime instant) offsetAt;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final hour in hours) _hour(context, hour)],
    ),
  );

  Widget _hour(BuildContext context, HourWeather hour) {
    final labels = AppLocalizations.of(context);
    final local = hour.at.add(offsetAt(hour.at));
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          end: AppSpacing.section,
          top: AppSpacing.small,
          bottom: AppSpacing.small,
        ),
        child: Column(
          children: [
            Text(TimeOfDay.fromDateTime(local).format(context)),
            Icon(
              skyIcon(hour.sky, night: local.hour < 6 || local.hour >= 18),
              semanticLabel: skyLabel(labels, hour.sky),
            ),
            Text(degrees(hour.temperature)),
            if (hour.rainChance case final chance?)
              Text(
                '${chance.round()}%',
                semanticsLabel: labels.wxRain('${chance.round()}'),
              ),
            if (hour.wind case final wind?)
              Text(
                labels.wxKnots('${wind.round()}'),
                semanticsLabel: windLabel(labels, wind, hour.windFrom),
              ),
          ],
        ),
      ),
    );
  }
}
