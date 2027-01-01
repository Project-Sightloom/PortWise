import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/app/app.dart';

void main() {
  testWidgets('Shell opens emergency help without login', (tester) async {
    await tester.pumpWidget(const PortWiseApp());
    await tester.pumpAndSettle();
    expect(find.text('PortWise'), findsOneWidget);
    expect(find.textContaining('No verified port data'), findsOneWidget);
    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency help'), findsOneWidget);
    expect(find.textContaining('contacts are unavailable'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('PortWise'), findsOneWidget);
  });
}
