import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/app/app.dart';

void main() {
  testWidgets('Shell opens emergency help without login', (tester) async {
    await tester.pumpWidget(const PortWiseApp());
    await tester.pumpAndSettle();
    expect(find.text('PortWise'), findsOneWidget);
    expect(
      find.textContaining('Choose a port for its local time'),
      findsOneWidget,
    );
    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency help'), findsOneWidget);
    expect(find.textContaining('Search country or port'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('PortWise'), findsOneWidget);
  });
  testWidgets('SOS remains reachable with large text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: const PortWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency help'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
