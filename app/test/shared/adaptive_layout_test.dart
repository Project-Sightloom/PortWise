import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/core/theme/theme_controller.dart';
import 'package:navyrix/features/home/presentation/harbour_heading.dart';
import 'package:navyrix/features/home/presentation/port_panel.dart';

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

  testWidgets('Home uses two columns only from medium width', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (width, columns) in const [
      (599.0, false),
      (600.0, true),
      (1280.0, true),
    ]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(const PortWiseApp());
      await tester.pumpAndSettle();
      final intro = tester.getRect(find.byType(HarbourHeading));
      final panel = tester.getRect(find.byType(PortPanel));
      expect(panel.left >= intro.right, columns, reason: 'width $width');
      expect(panel.top >= intro.bottom, !columns, reason: 'width $width');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Half-folded Flip keeps Home above the hinge', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(400, 800),
          displayFeatures: [
            DisplayFeature(
              bounds: Rect.fromLTWH(0, 390, 400, 20),
              type: DisplayFeatureType.hinge,
              state: DisplayFeatureState.postureHalfOpened,
            ),
          ],
        ),
        child: PortWiseApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('SOS')).bottom, lessThanOrEqualTo(390));
    final retry = find.descendant(
      of: find.byType(PortPanel),
      matching: find.byType(FilledButton),
    );
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    expect(tester.getRect(retry).bottom, lessThanOrEqualTo(390));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic Ocean Night with large text keeps Home usable', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ar')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(2),
        ),
        child: PortWiseApp(themeMode: ThemeMode.dark),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(PortPanel));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).brightness, Brightness.dark);
    final retry = find.descendant(
      of: find.byType(PortPanel),
      matching: find.byType(FilledButton),
    );
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    expect(tester.getSize(retry).height, greaterThanOrEqualTo(48));
    expect(tester.getRect(find.text('SOS')).top, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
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
