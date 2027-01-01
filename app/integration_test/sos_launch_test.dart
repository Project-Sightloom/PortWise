import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:navyrix/features/emergency/presentation/emergency_screen.dart';
import 'package:navyrix/main.dart' as app;
import 'package:navyrix/shared/widgets/sos_button.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SOS opens emergency help from a real app start', (tester) async {
    await app.main();

    // The launch art loops or waits on decoding, so poll instead of settling.
    for (var i = 0; i < 100 && find.byType(SosButton).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(SosButton), findsOneWidget);

    await tester.tap(find.byType(SosButton));
    for (var i = 0;
        i < 30 && find.byType(EmergencyScreen).evaluate().isEmpty;
        i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(EmergencyScreen), findsOneWidget);
  });
}
