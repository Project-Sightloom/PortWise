import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../domain/expense.dart';
import '../domain/expense_splitter.dart';
import '../../../core/money/money.dart';
import '../domain/trip.dart';
import 'trip_controller.dart';
import 'trip_labels.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({
    super.key,
    required this.controller,
    this.clock = DateTime.now,
  });

  final TripController controller;
  final DateTime Function() clock;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  late final Trip _trip = widget.controller.active!;
  ExpenseCategory _category = ExpenseCategory.taxi;
  String _amount = '';
  late String _currency = _trip.budgetCurrency;
  String _payer = me;
  late final Set<String> _sharing = _trip.people.toSet();
  bool _custom = false;
  final Map<String, String> _typed = {};
  String _note = '';

  Map<String, int>? _shares(int total) {
    final people = [
      for (final person in _trip.people)
        if (_sharing.contains(person)) person,
    ];
    if (people.isEmpty) return null;
    if (!_custom) return splitEqually(total, people);
    final shares = <String, int>{};
    for (final person in people) {
      final share = parseAmount(_typed[person] ?? '', _currency);
      if (share == null) return null;
      shares[person] = share;
    }
    return sharesMatch(total, shares) ? shares : null;
  }

  void _save(int total, Map<String, int> shares) {
    final now = widget.clock();
    widget.controller.addExpense(
      Expense(
        id: '${now.microsecondsSinceEpoch}',
        category: _category,
        amountMinor: total,
        currency: _currency,
        payer: _payer,
        shares: shares,
        at: now,
        note: _note.trim(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final total = parseAmount(_amount, _currency);
    final shares = total == null || total == 0 ? null : _shares(total);
    final group = _trip.people.length > 1;
    const number = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      body: ReadingBody(
        title: labels.expAdd,
        actions: const [SosButton()],
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              decoration: InputDecoration(
                labelText: labels.expAmount,
                errorText: _amount.trim().isNotEmpty && total == null
                    ? labels.tripBadAmount
                    : null,
              ),
              keyboardType: number,
              onChanged: (value) => setState(() => _amount = value),
            ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              itemHeight: null,
              initialValue: _currency,
              decoration: InputDecoration(labelText: labels.tripCurrency),
              items: [
                for (final code in currencyDecimals.keys)
                  DropdownMenuItem(value: code, child: Text(code)),
              ],
              onChanged: (value) =>
                  setState(() => _currency = value ?? _currency),
            ),
            DropdownButtonFormField<ExpenseCategory>(
              isExpanded: true,
              itemHeight: null,
              initialValue: _category,
              decoration: InputDecoration(labelText: labels.expCategory),
              items: [
                for (final category in ExpenseCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(expenseCategoryLabel(labels, category)),
                  ),
              ],
              onChanged: (value) => _category = value ?? _category,
            ),
            TextFormField(
              decoration: InputDecoration(labelText: labels.expNote),
              maxLength: 80,
              onChanged: (value) => _note = value,
            ),
            if (group) ...[
              DropdownButtonFormField<String>(
                isExpanded: true,
                itemHeight: null,
                initialValue: _payer,
                decoration: InputDecoration(labelText: labels.expPaidBy),
                items: [
                  for (final person in _trip.people)
                    DropdownMenuItem(
                      value: person,
                      child: Text(personLabel(labels, person)),
                    ),
                ],
                onChanged: (value) => _payer = value ?? _payer,
              ),
              const SizedBox(height: AppSpacing.section),
              Text(labels.expSplitBetween),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels.expCustom),
                value: _custom,
                onChanged: (value) => setState(() => _custom = value),
              ),
              for (final person in _trip.people) ...[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(personLabel(labels, person)),
                  value: _sharing.contains(person),
                  onChanged: (value) => setState(
                    () => value == true
                        ? _sharing.add(person)
                        : _sharing.remove(person),
                  ),
                ),
                if (_custom && _sharing.contains(person))
                  TextFormField(
                    key: ValueKey(person),
                    initialValue: _typed[person],
                    decoration: InputDecoration(
                      labelText: personLabel(labels, person),
                    ),
                    keyboardType: number,
                    onChanged: (value) =>
                        setState(() => _typed[person] = value),
                  ),
              ],
              if (_sharing.isEmpty) Text(labels.expNeedPerson),
              if (_custom && shares == null) Text(labels.expMismatch),
            ],
            const SizedBox(height: AppSpacing.section),
            FilledButton(
              onPressed: shares == null ? null : () => _save(total!, shares),
              child: Text(labels.expSave),
            ),
          ],
        ),
      ),
    );
  }
}
