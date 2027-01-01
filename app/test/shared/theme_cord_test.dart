import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/core/theme/theme_controller.dart';
import 'package:navyrix/shared/widgets/theme_cord.dart';

void main() {
  late List<ThemeMode> saved;

  Future<ThemeController> open(WidgetTester tester) async {
    saved = [];
    final controller = ThemeController(
      mode: ThemeMode.light,
      save: (mode) async => saved.add(mode),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(PortWiseApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> pull(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ThemeCord)),
    );
    // The first move only wins the gesture arena.
    await gesture.moveBy(const Offset(0, 20));
    await gesture.moveBy(Offset(0, distance));
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('A half pull springs back and changes nothing', (tester) async {
    final controller = await open(tester);
    await pull(tester, ThemeCord.threshold / 2);
    expect(saved, isEmpty);
    expect(controller.mode, ThemeMode.light);
  });

  testWidgets('A full pull switches theme, and pulling again switches back', (
    tester,
  ) async {
    final controller = await open(tester);
    await pull(tester, ThemeCord.threshold + 10);
    expect(controller.mode, ThemeMode.dark);
    await pull(tester, ThemeCord.threshold + 10);
    expect(controller.mode, ThemeMode.light);
    expect(saved, [ThemeMode.dark, ThemeMode.light]);
  });

  testWidgets('Tapping still opens the three theme choices', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('System Default'), findsOneWidget);
    expect(find.text('Harbour Day'), findsOneWidget);
    expect(find.text('Ocean Night'), findsOneWidget);
  });
}
