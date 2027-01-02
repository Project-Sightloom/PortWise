import 'package:material_ui/material_ui.dart';

import '../../../core/money/money.dart';
import '../domain/rate_table.dart';

/// What a round amount of each of [from] comes to in [to].
class RateLines extends StatelessWidget {
  const RateLines({
    super.key,
    required this.rates,
    required this.from,
    required this.to,
  });

  final RateTable rates;
  final Set<String> from;
  final String to;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final currency in from)
        if (currency != to)
          if (sampleRate(rates, currency, to) case final sample?)
            Text(
              '${formatAmount(sample.from, currency)} ≈ '
              '${formatAmount(sample.to, to)}',
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
    ],
  );
}
