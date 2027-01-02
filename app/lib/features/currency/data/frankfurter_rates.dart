import '../../../core/money/money.dart';
import '../../../core/net/fetch_json.dart';
import '../domain/rate_table.dart';

/// Frankfurter, free and open source, without a key. It blends the reference
/// rates that central banks publish.
Future<RateTable> frankfurterRates({JsonFetch fetch = fetchJson}) async =>
    parseFrankfurter(
      await fetch(
        Uri.https('api.frankfurter.dev', '/v2/rates', {
          'base': 'USD',
          'quotes': currencyDecimals.keys
              .where((code) => code != 'USD')
              .join(','),
        }),
      ),
    );

RateTable parseFrankfurter(Object? json) {
  final rates = <String, String>{};
  DateTime? oldest;
  if (json is List) {
    for (final row in json) {
      if (row
          case {
            'base': 'USD',
            'quote': final String code,
            'rate': final num rate,
            'date': final String day,
          }
          when currencyDecimals.containsKey(code)) {
        final date = DateTime.tryParse(day);
        if (date == null) continue;
        rates[code] = '$rate';
        if (oldest == null || date.isBefore(oldest)) oldest = date;
      }
    }
  }
  final table = oldest == null
      ? null
      : RateTable(perDollar: rates, oldest: oldest);
  if (table == null || table.perDollar.length < 2) {
    throw const FormatException('No rates');
  }
  return table;
}
