import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/data_credit.dart';
import '../../../shared/widgets/data_missing.dart';
import '../../../shared/widgets/live_builder.dart';
import '../data/rate_data.dart';
import '../domain/rate_table.dart';
import 'rate_lines.dart';

/// What a dollar and the home currency are worth at the chosen port.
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
          return DataMissing(
            title: labels.curTitle,
            state: state,
            onRetry: refresh,
          );
        }
        // Where the home currency is used, the dollar is the useful line.
        final rates = reading.value;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    labels.curTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                if (rates.has(local))
                  RateLines(
                    rates: rates,
                    from: local == 'USD' ? {home} : {'USD', home},
                    to: local,
                  )
                else
                  Text(labels.curNoRate),
                Text(labels.curNote),
                TextButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRouter.currency,
                    arguments: (local, home),
                  ),
                  child: Text(labels.curOpen),
                ),
                DataCredit(
                  reading: reading,
                  stale: state.stale,
                  busy: state.busy,
                  onRefresh: refresh,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
