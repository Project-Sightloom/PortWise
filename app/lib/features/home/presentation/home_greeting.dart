import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/minute_ticker.dart';
import '../domain/greeting.dart';

class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key, required this.clock});

  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return MinuteTicker(
      clock: clock,
      builder: (context, now) => Text(switch (greetingFor(now.toLocal())) {
        GreetingPeriod.morning => labels.greetingMorning,
        GreetingPeriod.afternoon => labels.greetingAfternoon,
        GreetingPeriod.evening => labels.greetingEvening,
        GreetingPeriod.night => labels.greetingNight,
      }, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
