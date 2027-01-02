import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../explore/presentation/place_labels.dart';
import '../domain/expense.dart';
import '../domain/trip.dart';

String personLabel(AppLocalizations labels, String person) =>
    person == me ? labels.expYou : person;

String expenseCategoryLabel(
  AppLocalizations labels,
  ExpenseCategory category,
) => switch (category) {
  ExpenseCategory.taxi => labels.expCatTaxi,
  ExpenseCategory.food => labels.expCatFood,
  ExpenseCategory.tickets => labels.expCatTickets,
  ExpenseCategory.shopping => labels.expCatShopping,
  ExpenseCategory.other => labels.expCatOther,
};

/// A UTC instant as port time.
String portTime(BuildContext context, DateTime instant, Duration offset) {
  final local = instant.toUtc().add(offset);
  return clockLabel(context, local.hour * 60 + local.minute);
}

String portDate(BuildContext context, DateTime instant, Duration offset) =>
    MaterialLocalizations.of(context)
        .formatShortDate(instant.toUtc().add(offset));

/// Asks before something that cannot be undone.
Future<bool> confirmAction(
  BuildContext context, {
  required String question,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
