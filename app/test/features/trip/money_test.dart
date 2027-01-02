import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/trip/domain/expense.dart';
import 'package:navyrix/features/trip/domain/expense_splitter.dart';
import 'package:navyrix/features/trip/domain/money.dart';
import 'package:navyrix/features/trip/domain/trip_budget.dart';

void main() {
  test('splits add up to the total', () {
    const people = ['a', 'b', 'c'];
    expect(splitEqually(10000, people).values, [3334, 3333, 3333]);
    expect(splitEqually(100, people).values, [34, 33, 33]);
    expect(splitEqually(2, people).values, [1, 1, 0]);
    expect(() => splitEqually(100, const []), throwsArgumentError);
    expect(sharesMatch(100, const {'a': 60, 'b': 40}), isTrue);
    expect(sharesMatch(100, const {'a': 60, 'b': 39}), isFalse);
  });

  test('amounts keep each currency\'s decimal places', () {
    expect(parseAmount('1,250.5', 'INR'), 125050);
    expect(parseAmount('1.234', 'KWD'), 1234);
    expect(parseAmount('100', 'JPY'), 100);
    expect(parseAmount('1.5', 'JPY'), isNull);
    expect(parseAmount('1.234', 'INR'), isNull);
    expect(parseAmount('-1', 'INR'), isNull);
    expect(parseAmount('9999999999999', 'INR'), isNull);
    expect(() => parseAmount('1', 'XXX'), throwsArgumentError);
    expect(formatAmount(5, 'KWD'), 'KWD 0.005');
    expect(formatAmount(-300, 'USD'), '-USD 3.00');
  });

  test('balances add up to zero and currencies stay apart', () {
    Expense expense(String currency, String payer) => Expense(
      id: '$currency$payer',
      category: ExpenseCategory.food,
      amountMinor: 100,
      currency: currency,
      payer: payer,
      shares: splitEqually(100, const ['a', 'b', 'c']),
      at: DateTime.utc(2027),
    );
    final expenses = [expense('INR', 'a'), expense('USD', 'b')];
    for (final people in balances(expenses).values) {
      expect(people.values.fold(0, (sum, value) => sum + value), 0);
    }
    expect(spentBy('a', expenses), {'INR': 34, 'USD': 34});
  });
}
