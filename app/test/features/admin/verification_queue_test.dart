import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/features/admin/data/admin_server.dart';
import 'package:navyrix/features/admin/presentation/verification_queue.dart';
import 'package:navyrix/l10n/app_localizations.dart';

class _Server extends AdminServer {
  const _Server(this.rows);

  final List<AdminRow> rows;

  @override
  Future<List<AdminRow>> run(
    String operation, [
    Map<String, Object?> fields = const {},
  ]) async => rows;
}

Future<void> _show(WidgetTester tester, List<AdminRow> rows) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: VerificationQueue(server: _Server(rows))),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final state in ['pending', 'verified']) {
    testWidgets('My own $state request has a note and no buttons', (
      tester,
    ) async {
      await _show(tester, [
        {'id': '1', 'name': 'Asha', 'state': state, 'own': true},
      ]);
      expect(find.text('Another reviewer must check this.'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });
  }

  testWidgets('Another member can be approved or rejected', (tester) async {
    await _show(tester, [
      {'id': '2', 'name': 'Ravi', 'state': 'pending', 'own': false},
    ]);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Another reviewer must check this.'), findsNothing);
  });

  testWidgets('A row from the older server keeps its buttons', (tester) async {
    await _show(tester, [
      {'id': '3', 'name': 'Ravi', 'state': 'verified'},
    ]);
    expect(find.text('Revoke'), findsOneWidget);
  });
}
