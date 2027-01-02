import '../../../core/net/fetch_json.dart';
import '../domain/rate_table.dart';

/// ExchangeRate-API's open endpoint: no key, updated daily, may be cached, and
/// its credit link must be shown (exchangerate-api.com/docs/free).
Future<RateTable> exchangeRateApi({JsonFetch fetch = fetchJson}) async =>
    parseExchangeRateApi(
      await fetch(Uri.https('open.er-api.com', '/v6/latest/USD')),
    );

RateTable parseExchangeRateApi(Object? json) {
  if (json case {
    'result': 'success',
    'base_code': 'USD',
    'time_last_update_unix': final int seconds,
    'rates': final Map<String, Object?> rates,
  }) {
    final table = RateTable(
      perDollar: {
        for (final MapEntry(:key, :value) in rates.entries)
          if (value is num) key: '$value',
      },
      oldest: DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true),
    );
    if (table.perDollar.length > 1) return table;
  }
  throw const FormatException('No rates');
}
