import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/currency/data/exchange_rate_api.dart';
import 'package:navyrix/features/currency/data/frankfurter_rates.dart';
import 'package:navyrix/features/currency/domain/rate_table.dart';

void main() {
  final rates = RateTable(
    perDollar: {
      'INR': '90.125',
      'JPY': '150',
      'KWD': '0.3072',
      'IDR': '16000',
      'EUR': '0',
      'XXX': '5',
    },
    oldest: DateTime.utc(2027, 1, 1),
  );

  test('converts between currencies with different decimal places', () {
    expect(rates.convert(10000, 'USD', 'INR'), 901250);
    expect(rates.convert(10000, 'USD', 'JPY'), 15000);
    expect(rates.convert(10000, 'USD', 'KWD'), 30720);
    expect(rates.convert(30720, 'KWD', 'USD'), 10000);
    expect(rates.convert(15000, 'JPY', 'KWD'), 30720);
  });

  test('rounds once, half up', () {
    // 0.02 USD is 1.8025 INR and 0.04 USD is 3.605 INR.
    expect(rates.convert(2, 'USD', 'INR'), 180);
    expect(rates.convert(4, 'USD', 'INR'), 361);
  });

  test('an unknown rate or a huge result is null, never zero', () {
    expect(rates.convert(100, 'USD', 'EUR'), isNull);
    expect(rates.convert(100, 'GBP', 'USD'), isNull);
    expect(rates.convert(100000000000, 'USD', 'IDR'), isNull);
    expect(rates.has('XXX'), isFalse);
  });

  test('sample amounts are large enough to read', () {
    expect(sampleRate(rates, 'USD', 'INR'), (from: 100, to: 9013));
    final small = sampleRate(rates, 'IDR', 'USD')!;
    expect(small.to, greaterThanOrEqualTo(100));
  });

  test('survives saving', () {
    final copy = RateTable.fromJson(rates.toJson());
    expect(copy.perDollar, rates.perDollar);
    expect(copy.oldest, rates.oldest);
  });

  test('reads Frankfurter and keeps the oldest date', () {
    final table = parseFrankfurter([
      {'date': '2026-12-31', 'base': 'USD', 'quote': 'INR', 'rate': 90.1},
      {'date': '2026-12-24', 'base': 'USD', 'quote': 'LKR', 'rate': 305},
      {'date': '2026-12-31', 'base': 'EUR', 'quote': 'AED', 'rate': 4},
    ]);
    expect(table.perDollar, {'INR': '90.1', 'LKR': '305', 'USD': '1'});
    expect(table.oldest, DateTime(2026, 12, 24));
  });

  test('reads ExchangeRate-API', () {
    final table = parseExchangeRateApi({
      'result': 'success',
      'base_code': 'USD',
      'time_last_update_unix': 1798848000,
      'rates': {'USD': 1, 'INR': 90.1, 'ABC': 2},
    });
    expect(table.perDollar, {'INR': '90.1', 'USD': '1'});
  });

  test('refuses answers that are not rates', () {
    for (final json in [
      null,
      <Object?>[],
      <String, Object?>{'result': 'error'},
    ]) {
      expect(() => parseFrankfurter(json), throwsFormatException);
      expect(() => parseExchangeRateApi(json), throwsFormatException);
    }
  });
}
