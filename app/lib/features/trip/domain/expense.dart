import '../../../core/money/money.dart';

enum ExpenseCategory { taxi, food, tickets, shopping, other }

/// Money actually spent. Place prices are estimates and are kept elsewhere.
class Expense {
  const Expense({
    required this.id,
    required this.category,
    required this.amountMinor,
    required this.currency,
    required this.payer,
    required this.shares,
    required this.at,
    this.note = '',
  });

  /// Throws if the stored data is not a sound expense.
  factory Expense.fromJson(Map<String, Object?> json) {
    final currency = json['currency']! as String;
    final amount = json['amount']! as int;
    if (!currencyDecimals.containsKey(currency) || amount < 0) {
      throw const FormatException('Bad expense');
    }
    return Expense(
      id: json['id']! as String,
      category: ExpenseCategory.values.byName(json['category']! as String),
      amountMinor: amount,
      currency: currency,
      payer: json['payer']! as String,
      shares: (json['shares']! as Map).cast<String, int>(),
      at: DateTime.parse(json['at']! as String),
      note: json['note'] as String? ?? '',
    );
  }

  final String id;
  final ExpenseCategory category;
  final int amountMinor;
  final String currency;
  final String payer;

  /// Each person's part in minor units. The parts add up to [amountMinor].
  final Map<String, int> shares;
  final DateTime at;
  final String note;

  Map<String, Object?> toJson() => {
    'id': id,
    'category': category.name,
    'amount': amountMinor,
    'currency': currency,
    'payer': payer,
    'shares': shares,
    'at': at.toUtc().toIso8601String(),
    'note': note,
  };
}
