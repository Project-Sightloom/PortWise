import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/core/theme/theme_controller.dart';

void main() {
  testWidgets('Resize with large text, a cutout and reduced motion', (
    tester,
  ) async {
    final controller = ThemeController(
      mode: ThemeMode.light,
      save: (_) async {},
    );
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final size in const [
      Size(320, 568),
      Size(600, 720),
      Size(840, 720),
      Size(980, 320),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: const EdgeInsets.only(top: 32, bottom: 16),
            textScaler: const TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: PortWiseApp(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      final sos = tester.getRect(find.widgetWithText(FilledButton, 'SOS'));
      expect(sos.top, greaterThanOrEqualTo(32));
      expect(sos.height, greaterThanOrEqualTo(48));
      expect(sos.right, lessThanOrEqualTo(size.width));
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeAnimationDuration, Duration.zero);
      await tester.tap(find.text('SOS'));
      await tester.pumpAndSettle();
      expect(find.text('Emergency help'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Keyboard opens SOS without a pointer', (tester) async {
    await tester.pumpWidget(const PortWiseApp());
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Emergency help'), findsOneWidget);
  });

  testWidgets('Arabic uses RTL and avoids the centre hinge', (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ar')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(800, 600),
          displayFeatures: [
            DisplayFeature(
              bounds: Rect.fromLTWH(390, 0, 20, 600),
              type: DisplayFeatureType.hinge,
              state: DisplayFeatureState.unknown,
            ),
          ],
        ),
        child: PortWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
    final sos = find.text('SOS');
    expect(Directionality.of(tester.element(sos)), TextDirection.rtl);
    expect(tester.getRect(sos).left, greaterThanOrEqualTo(410));
    await tester.tap(sos);
    await tester.pumpAndSettle();
    expect(find.text('مساعدة طارئة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
