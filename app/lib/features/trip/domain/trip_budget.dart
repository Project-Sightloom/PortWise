import 'expense.dart';

/// [person]'s own share of the spending, kept apart for each currency because
/// no exchange rate is connected.
Map<String, int> spentBy(String person, List<Expense> expenses) {
  final totals = <String, int>{};
  for (final expense in expenses) {
    final share = expense.shares[person];
    if (share == null) continue;
    totals[expense.currency] = (totals[expense.currency] ?? 0) + share;
  }
  return totals;
}

/// What each person is owed (positive) or owes (negative), per currency.
/// The balances of one currency add up to zero.
Map<String, Map<String, int>> balances(List<Expense> expenses) {
  final result = <String, Map<String, int>>{};
  for (final expense in expenses) {
    final currency = result.putIfAbsent(expense.currency, () => {});
    void add(String person, int amount) =>
        currency[person] = (currency[person] ?? 0) + amount;
    add(expense.payer, expense.amountMinor);
    for (final MapEntry(:key, :value) in expense.shares.entries) {
      add(key, -value);
    }
  }
  return result;
}
