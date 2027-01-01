import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/core/theme/app_spacing.dart';
import 'package:navyrix/core/theme/app_theme.dart';

void main() {
  final corners = BorderRadius.circular(AppSpacing.radius);

  double contrast(Color first, Color second) {
    final a = first.computeLuminance() + 0.05;
    final b = second.computeLuminance() + 0.05;
    return a > b ? a / b : b / a;
  }

  for (final theme in [AppTheme.day, AppTheme.night]) {
    final name = theme.brightness.name;
    final colors = theme.colorScheme;

    test('Input borders are rounded and visible in $name', () {
      final input = theme.inputDecorationTheme;
      for (final (border, color) in [
        (input.enabledBorder, colors.onSurfaceVariant),
        (input.focusedBorder, colors.primary),
        (input.errorBorder, colors.error),
        (input.focusedErrorBorder, colors.error),
        (input.disabledBorder, colors.outlineVariant),
      ]) {
        expect(border, isA<OutlineInputBorder>());
        expect((border! as OutlineInputBorder).borderRadius, corners);
        expect(border.borderSide.color, color);
      }
      // WCAG 1.4.11 asks 3 to 1 for the edge that identifies a control.
      final edge = input.enabledBorder!.borderSide.color;
      expect(
        contrast(edge, theme.scaffoldBackgroundColor),
        greaterThanOrEqualTo(3),
      );
    });

    test('Focused outlined buttons stay distinct in $name', () {
      final side = theme.outlinedButtonTheme.style!.side!.resolve({
        WidgetState.focused,
      })!;
      expect(side.color, colors.primary);
      expect(side.width, 2);
    });

    testWidgets('Outlined buttons use the approved shape in $name', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                OutlinedButton(onPressed: () {}, child: const Text('on')),
                const OutlinedButton(onPressed: null, child: Text('off')),
              ],
            ),
          ),
        ),
      );
      Material surface(String label) => tester.widget<Material>(
        find.descendant(
          of: find.widgetWithText(OutlinedButton, label),
          matching: find.byType(Material),
        ),
      );
      for (final (label, color) in [
        ('on', colors.onSurfaceVariant),
        ('off', colors.outlineVariant),
      ]) {
        final shape = surface(label).shape! as RoundedRectangleBorder;
        expect(shape.borderRadius, corners);
        expect(shape.side.color, color);
        expect(
          tester.getSize(find.widgetWithText(OutlinedButton, label)).height,
          greaterThanOrEqualTo(AppSpacing.touchTarget),
        );
      }
    });

    testWidgets('Dialog text keeps the app line spacing in $name', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: AlertDialog(title: Text('title'), content: Text('content')),
          ),
        ),
      );
      double? height(String text) => tester
          .renderObject<RenderParagraph>(find.text(text))
          .text
          .style
          ?.height;
      expect(height('title'), 1.5);
      expect(height('content'), greaterThanOrEqualTo(1.4));
      expect(theme.snackBarTheme.contentTextStyle?.height, 1.5);
    });

    test('Dialogs and messages match the design in $name', () {
      final dialog = theme.dialogTheme;
      expect(dialog.backgroundColor, colors.surface);
      expect((dialog.shape! as RoundedRectangleBorder).borderRadius, corners);
      expect(dialog.titleTextStyle?.fontSize, 18);
      expect(dialog.titleTextStyle?.color, colors.onSurface);

      final message = theme.snackBarTheme;
      expect(message.behavior, SnackBarBehavior.floating);
      expect((message.shape! as RoundedRectangleBorder).borderRadius, corners);
      expect(message.backgroundColor, colors.onSurface);
      expect(message.contentTextStyle?.color, colors.surface);
    });
  }
}
