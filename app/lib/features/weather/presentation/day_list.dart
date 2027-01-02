import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/forecast_time.dart';
import 'weather_labels.dart';

class DayList extends StatelessWidget {
  const DayList({super.key, required this.days});

  final List<DayWeather> days;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final format = MaterialLocalizations.of(context);
    return Column(
      children: [
        for (final (:date, :summary) in days)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(skyIcon(summary.sky)),
            title: Text(
              '${format.formatMediumDate(date)} · '
              '${rangeLabel(labels, summary)}',
            ),
            subtitle: Text(
              [
                skyLabel(labels, summary.sky),
                if (summary.rainChance case final chance?)
                  labels.wxRain('${chance.round()}'),
                if (summary.strongest case final wind?)
                  labels.wxGust('${wind.round()}'),
              ].join(' · '),
            ),
          ),
      ],
    );
  }
}
