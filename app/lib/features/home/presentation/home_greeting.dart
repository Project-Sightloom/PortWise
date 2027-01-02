import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/minute_ticker.dart';
import '../../ports/domain/port.dart';
import '../domain/port_time.dart';
import '../domain/greeting.dart';

class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key, required this.clock, this.port, this.name});

  final DateTime Function() clock;
  final String? name;
  final Port? port;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return MinuteTicker(
      clock: clock,
      builder: (context, now) {
        final first = name?.trim().split(RegExp(r'\s+')).first;
        final offset = port?.offsetAt(now);
        final local = offset == null
            ? now.toLocal()
            : portLocalTime(now, offset);
        final greeting = switch (greetingFor(local)) {
          GreetingPeriod.morning => labels.greetingMorning,
          GreetingPeriod.afternoon => labels.greetingAfternoon,
          GreetingPeriod.evening => labels.greetingEvening,
          GreetingPeriod.night => labels.greetingNight,
        };
        return Text(
          first == null || first.isEmpty ? greeting : '$greeting, $first',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
        );
      },
    );
  }
}
