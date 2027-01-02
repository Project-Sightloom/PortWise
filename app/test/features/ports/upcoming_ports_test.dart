import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/core/storage/text_store.dart';
import 'package:navyrix/features/ports/presentation/upcoming_ports.dart';
import 'package:navyrix/features/ports/presentation/port_choice.dart';
import 'package:navyrix/l10n/app_localizations.dart';

class _Storage implements TextStore {
  _Storage([this.value]);
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String text) async {
    value = text;
  }
}

void main() {
  testWidgets(
    'Upcoming ports keep their order across restarts without changing the current port',
    (tester) async {
      final store = _Storage();
      final choice = PortChoice(_Storage('"INBOM"'));
      final ports = UpcomingPorts(store);
      addTearDown(choice.dispose);
      addTearDown(ports.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: UpcomingPortCard(choice: choice, ports: ports),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(ports.value, isEmpty);
      await tester.tap(find.text('Add a port'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'SGSIN');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Singapore'));
      await tester.pumpAndSettle();
      expect(choice.value?.code, 'INBOM');
      await tester.tap(find.byTooltip('Add a port'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'LKCMB');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Colombo'));
      await tester.pumpAndSettle();
      final reopened = UpcomingPorts(store);
      addTearDown(reopened.dispose);
      await tester.pumpAndSettle();
      expect(reopened.value.map((p) => p.code), ['SGSIN', 'LKCMB']);
      reopened.remove(reopened.value.first);
      expect(store.value, '["LKCMB"]');
      expect(choice.value?.code, 'INBOM');
    },
  );
}
