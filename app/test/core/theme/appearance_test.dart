import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/core/theme/app_theme.dart';
import 'package:navyrix/core/theme/app_typography.dart';
import 'package:navyrix/core/theme/theme_controller.dart';
import 'package:navyrix/core/theme/theme_preferences.dart';

void main() {
  test('Stored appearance restores safely', () {
    for (final mode in ThemeMode.values) {
      expect(ThemePreferences.decode(mode.name), mode);
    }
    expect(ThemePreferences.decode(null), ThemeMode.system);
    expect(ThemePreferences.decode('unknown'), ThemeMode.system);
  });

  test('Rejects a second selection while saving', () async {
    final write = Completer<void>();
    final controller = ThemeController(
      mode: ThemeMode.system,
      save: (_) => write.future,
    );
    addTearDown(controller.dispose);
    final first = controller.select(ThemeMode.dark);
    expect(await controller.select(ThemeMode.light), isFalse);
    expect(controller.mode, ThemeMode.system);
    write.complete();
    expect(await first, isTrue);
    expect(controller.mode, ThemeMode.dark);
  });

  for (final theme in [AppTheme.day, AppTheme.night]) {
    test('Typography and contrast in ${theme.brightness.name}', () {
      final text = theme.textTheme;
      expect(text.headlineSmall?.fontFamily, 'Manrope');
      expect(text.bodyMedium?.fontFamily, 'Inter');
      expect(AppTypography.numeric(text)?.fontFamily, 'IBM Plex Mono');
      final colors = theme.colorScheme;
      for (final pair in [
        (colors.onSurface, theme.scaffoldBackgroundColor),
        (colors.onSurfaceVariant, colors.surface),
        (colors.onPrimary, colors.primary),
        (colors.onSecondary, colors.secondary),
        (colors.onError, colors.error),
      ]) {
        final a = pair.$1.computeLuminance() + 0.05;
        final b = pair.$2.computeLuminance() + 0.05;
        expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
      }
    });
  }

  testWidgets('System mode follows the device brightness', (tester) async {
    final platform = tester.binding.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const PortWiseApp());
    for (final brightness in [Brightness.dark, Brightness.light]) {
      platform.platformBrightnessTestValue = brightness;
      await tester.pumpAndSettle();
      final theme = Theme.of(tester.element(find.text('PortWise')));
      expect(theme.brightness, brightness);
    }
  });

  testWidgets('Menu saves Ocean Night and shows the current choice', (
    tester,
  ) async {
    ThemeMode? saved;
    final controller = ThemeController(
      mode: ThemeMode.system,
      save: (value) async {
        saved = value;
      },
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(PortWiseApp(controller: controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ocean Night'));
    await tester.pumpAndSettle();
    expect(saved, ThemeMode.dark);
    final theme = Theme.of(tester.element(find.text('PortWise')));
    expect(theme.brightness, Brightness.dark);
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
