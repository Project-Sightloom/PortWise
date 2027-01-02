import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/money/money.dart';
import '../domain/trip.dart';
import '../domain/trip_budget.dart';
import 'trip_labels.dart';

/// Spending, the remaining budget and who owes whom.
class ExpensesSection extends StatelessWidget {
  const ExpensesSection({super.key, required this.trip, this.onRemove});

  final Trip trip;

  /// Null for past trips, which are read only.
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final spent = spentBy(me, trip.expenses);
    final budget = trip.budgetMinor;
    final left = budget == null
        ? null
        : budget - (spent[trip.budgetCurrency] ?? 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            labels.expTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        if (trip.expenses.isEmpty) Text(labels.expNone),
        for (final MapEntry(:key, :value) in spent.entries)
          Text(labels.expSpent(formatAmount(value, key))),
        if (left != null)
          Text(
            left < 0
                ? labels.expOver(formatAmount(-left, trip.budgetCurrency))
                : labels.expLeft(formatAmount(left, trip.budgetCurrency)),
          ),
        if (budget != null &&
            spent.keys.any((code) => code != trip.budgetCurrency))
          Text(labels.expOtherCurrency),
        for (final expense in trip.expenses)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${expenseCategoryLabel(labels, expense.category)} · '
              '${formatAmount(expense.amountMinor, expense.currency)}',
            ),
            subtitle: Text(
              [
                '${labels.expPaidBy}: ${personLabel(labels, expense.payer)}',
                if (expense.note.isNotEmpty) expense.note,
              ].join(' · '),
            ),
            trailing: onRemove == null
                ? null
                : IconButton(
                    tooltip: labels.expDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final confirmed = await confirmAction(
                        context,
                        question: labels.expDeleteConfirm,
                        action: labels.expDelete,
                      );
                      if (confirmed) onRemove!(expense.id);
                    },
                  ),
          ),
        if (trip.people.length > 1) ...[
          for (final MapEntry(key: currency, value: people) in balances(
            trip.expenses,
          ).entries)
            for (final MapEntry(key: person, value: amount) in people.entries)
              if (amount != 0)
                Text(
                  amount < 0
                      ? labels.expOwes(
                          personLabel(labels, person),
                          formatAmount(-amount, currency),
                        )
                      : labels.expOwed(
                          personLabel(labels, person),
                          formatAmount(amount, currency),
                        ),
                ),
          Text(labels.expNoPayment),
        ],
      ],
    );
  }
}
