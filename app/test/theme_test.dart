import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/core/theme/app_colors.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Approved palette and SOS in ${mode.name}', (tester) async {
      await tester.pumpWidget(PortWiseApp(themeMode: mode));
      await tester.pumpAndSettle();
      final theme = Theme.of(tester.element(find.text('PortWise')));
      expect(theme.scaffoldBackgroundColor, mode == ThemeMode.dark
          ? AppColors.nightBackground : AppColors.dayBackground);
      await tester.tap(find.text('SOS'));
      await tester.pumpAndSettle();
      expect(find.text('Emergency help'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
