import '../../../core/data/live_data.dart';
import '../../../core/storage/text_store.dart';
import '../domain/rate_table.dart';
import 'exchange_rate_api.dart';
import 'frankfurter_rates.dart';

/// There is one table for everyone, so the query is always the same.
typedef RateData = LiveData<String, RateTable>;

const rateQuery = 'USD';

/// The rates are published about once a day.
final rateData = RateData(
  store: PreferencesTextStore('currency.rates'),
  maxAge: const Duration(hours: 6),
  sources: [
    DataSource(
      name: 'Central bank rates from Frankfurter',
      link: 'https://frankfurter.dev',
      fetch: (_) => frankfurterRates(),
    ),
    DataSource(
      name: 'Rates By Exchange Rate API',
      link: 'https://www.exchangerate-api.com',
      fetch: (_) => exchangeRateApi(),
    ),
  ],
  keyOf: (query) => query,
  encode: (table) => table.toJson(),
  decode: (json) => RateTable.fromJson((json! as Map).cast()),
);
