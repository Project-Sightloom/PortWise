import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/core/theme/theme_controller.dart';

void main() {
  test('Theme changes only after successful save', () async {
    ThemeMode? saved;
    final controller = ThemeController(
      mode: ThemeMode.system,
      save: (mode) async { saved = mode; },
    );
    addTearDown(controller.dispose);
    expect(await controller.select(ThemeMode.dark), isTrue);
    expect(saved, ThemeMode.dark);
    expect(controller.mode, ThemeMode.dark);
  });

  test('Failed save preserves previous appearance', () async {
    final controller = ThemeController(
      mode: ThemeMode.light,
      save: (_) async { throw Exception('Storage unavailable'); },
    );
    addTearDown(controller.dispose);
    expect(await controller.select(ThemeMode.dark), isFalse);
    expect(controller.mode, ThemeMode.light);
    expect(controller.saving, isFalse);
  });
}
