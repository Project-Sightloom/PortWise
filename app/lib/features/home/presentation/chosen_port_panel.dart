import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../currency/presentation/currency_card.dart';
import '../../ports/data/port_currency.dart';
import '../../ports/domain/port.dart';
import '../../weather/presentation/weather_card.dart';
import 'port_clock.dart';

/// The port the user picked, with its local time, weather and money.
class ChosenPortPanel extends StatelessWidget {
  const ChosenPortPanel({
    super.key,
    required this.port,
    required this.clock,
    required this.homeCurrency,
    required this.onChange,
  });

  final Port port;
  final DateTime Function() clock;
  final String homeCurrency;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (port.offsetAt(clock()) != null) ...[
          PortClock(clock: clock, offsetAt: (now) => port.offsetAt(now)!),
          const SizedBox(height: AppSpacing.section),
        ],
        StatusPanel(
          icon: const Icon(Icons.anchor),
          title: '${port.name}, ${port.country}',
          message: labels.portOnlyTime,
          action: TextButton(
            onPressed: onChange,
            child: Text(labels.portChange),
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        WeatherCard(port: port, clock: clock),
        if (portCurrency(port) case final local?) ...[
          const SizedBox(height: AppSpacing.section),
          CurrencyCard(local: local, home: homeCurrency),
        ],
      ],
    );
  }
}
