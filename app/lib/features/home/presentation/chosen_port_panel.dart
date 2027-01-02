import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../currency/presentation/currency_card.dart';
import '../../ports/data/port_currency.dart';
import '../../ports/domain/port.dart';
import '../../weather/presentation/weather_card.dart';

/// The port the user picked, with its local time, weather and money.
class ChosenPortPanel extends StatelessWidget {
  const ChosenPortPanel({
    super.key,
    required this.port,
    required this.clock,
    required this.homeCurrency,
  });

  final Port port;
  final DateTime Function() clock;
  final String homeCurrency;

  @override
  Widget build(BuildContext context) {
    final local = portCurrency(port);
    final weather = WeatherCard(port: port, clock: clock);
    final currency = local == null
        ? null
        : CurrencyCard(local: local, home: homeCurrency);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.section),
      child: LayoutBuilder(
        builder: (context, bounds) {
          if (currency == null) return weather;
          if (bounds.maxWidth >= 340 &&
              MediaQuery.textScalerOf(context).scale(16) <= 18) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: weather),
                const SizedBox(width: 8),
                Expanded(child: currency),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [weather, currency],
          );
        },
      ),
    );
  }
}
