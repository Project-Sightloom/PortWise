import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/weather_summary.dart';
import 'weather_labels.dart';

/// Thunder and gales in the forecast. Empty when there are none.
class WeatherWarnings extends StatelessWidget {
  const WeatherWarnings({super.key, required this.summary});

  final WeatherSummary? summary;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final text in warningsFor(AppLocalizations.of(context), summary))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(Icons.warning_amber_rounded, color: color),
              ),
              const SizedBox(width: AppSpacing.small),
              Expanded(
                child: Text(text, style: TextStyle(color: color)),
              ),
            ],
          ),
      ],
    );
  }
}
