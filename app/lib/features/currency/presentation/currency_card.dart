import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/port_reading.dart';
import '../../../shared/widgets/live_builder.dart';
import '../data/rate_data.dart';
import '../domain/rate_table.dart';
import '../../../core/money/money.dart';

/// What the local currency is worth back home.
class CurrencyCard extends StatelessWidget {
  const CurrencyCard({
    super.key,
    required this.local,
    required this.home,
    this.data,
  });

  final String local;
  final String home;
  final RateData? data;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return LiveBuilder<String, RateTable>(
      data: data ?? rateData,
      query: rateQuery,
      builder: (context, state, refresh) {
        final reading = state.reading;
        if (reading == null) {
          return PortReading(
            title: labels.curTitle,
            state: state,
            onRetry: refresh,
          );
        }
        final from = local == home && local != 'USD' ? 'USD' : local;
        final quote = from == home
            ? null
            : sampleRate(reading.value, from, home);
        return PortReading(
          title: labels.curTitle,
          state: state,
          onRetry: refresh,
          onOpen: () => Navigator.pushNamed(
            context,
            AppRouter.currency,
            arguments: (local, home),
          ),
          child: quote == null
              ? Text(from == home ? home : labels.curNoRate)
              : Text(
                  '${formatAmount(quote.from, from)} ≈ ${formatAmount(quote.to, home)}',
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
        );
      },
    );
  }
}
