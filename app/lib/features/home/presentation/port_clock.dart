import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/minute_ticker.dart';
import '../domain/port_time.dart';
import 'clock_text.dart';

class PortClock extends StatelessWidget {
  const PortClock({super.key, required this.clock, required this.offsetAt});

  final DateTime Function() clock;

  /// The difference from UTC at an instant, as daylight saving can change it.
  final Duration Function(DateTime instant) offsetAt;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final numbers = AppTypography.numeric(theme.textTheme);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(labels.portTime, style: theme.textTheme.titleSmall),
              MinuteTicker(
                clock: clock,
                builder: (context, now) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clockText(portLocalTime(now, offsetAt(now))),
                      textDirection: TextDirection.ltr,
                      style: numbers?.copyWith(
                        fontSize: theme.textTheme.headlineSmall?.fontSize,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      formatUtcOffset(offsetAt(now)),
                      textDirection: TextDirection.ltr,
                      style: numbers?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
