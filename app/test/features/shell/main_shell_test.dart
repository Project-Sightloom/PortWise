import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/core/theme/app_spacing.dart';
import 'package:navyrix/features/home/presentation/home_screen.dart';
import 'package:navyrix/features/shell/presentation/curved_dock.dart';
import 'package:navyrix/features/shell/presentation/dock_painter.dart';

void main() {
  Finder tab(String label) =>
      find.descendant(of: find.byType(CurvedDock), matching: find.text(label));

  int selected(WidgetTester tester) =>
      tester.widget<CurvedDock>(find.byType(CurvedDock)).selected;

  testWidgets('Dock order, tab switching, SOS and back to Home', (
    tester,
  ) async {
    await tester.pumpWidget(const PortWiseApp());
    await tester.pumpAndSettle();
    final labels = ['Plan Trip', 'Community', 'Home', 'Explore', 'Saved'];
    final positions = [for (final l in labels) tester.getCenter(tab(l)).dx];
    expect(positions, [...positions]..sort());
    expect(selected(tester), 2);

    for (final label in ['Plan Trip', 'Community', 'Explore', 'Saved']) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(selected(tester), labels.indexOf(label));
      expect(
        find.text('Not available yet'),
        label == 'Explore' ? findsNothing : findsOneWidget,
      );
      expect(find.text('SOS'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    }

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(selected(tester), 2);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resting icons sit inside the bar, not across its edge', (
    tester,
  ) async {
    await tester.pumpWidget(const PortWiseApp());
    await tester.pumpAndSettle();
    final barTop =
        tester.getTopLeft(find.byType(CurvedDock)).dy +
        AppSpacing.touchTarget / 2;
    final icons = find.descendant(
      of: find.byType(CurvedDock),
      matching: find.byIcon(Icons.explore_outlined),
    );
    expect(tester.getTopLeft(icons).dy, greaterThanOrEqualTo(barTop + 4));
  });

  testWidgets('Dock uses the theme surface, not a default grey', (
    tester,
  ) async {
    await tester.pumpWidget(const PortWiseApp(themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();
    final paint = tester.widget<CustomPaint>(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is DockPainter,
      ),
    );
    expect(
      (paint.painter! as DockPainter).color,
      Theme.of(tester.element(find.byType(CurvedDock))).colorScheme.surface,
    );
  });

  testWidgets('Arabic dock mirrors and large text does not overflow', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ar')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
          disableAnimations: true,
        ),
        child: PortWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
    final saved = tester.getCenter(tab('المحفوظات')).dx;
    final plan = tester.getCenter(tab('خطط رحلتك')).dx;
    expect(saved, lessThan(plan));
    await tester.tap(tab('المحفوظات'));
    await tester.pump();
    expect(selected(tester), 4);
    expect(tester.takeException(), isNull);
  });
}
