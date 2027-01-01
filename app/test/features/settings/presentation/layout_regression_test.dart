import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/core/theme/app_spacing.dart';
import 'package:navyrix/core/theme/app_theme.dart';
import 'package:navyrix/features/onboarding/data/onboarding_repository.dart';
import 'package:navyrix/features/onboarding/onboarding_controller.dart';
import 'package:navyrix/features/onboarding/presentation/permission_education.dart';
import 'package:navyrix/features/settings/presentation/settings_screen.dart';
import 'package:navyrix/l10n/app_localizations.dart';

class _EmptyStore implements OnboardingRepository {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> clear() async {}

  @override
  Future<void> save(String value) async {}
}

Future<void> _show(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.day,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: screen,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Legal heading keeps a section gap above search', (tester) async {
    final flow = OnboardingController(_EmptyStore());
    addTearDown(flow.dispose);
    await _show(tester, SettingsScreen(flow: flow));
    final heading = tester.getRect(find.text('Legal'));
    final search = tester.getRect(find.byType(TextField));
    expect(
      search.top - heading.bottom,
      greaterThanOrEqualTo(AppSpacing.section),
    );
  });

  testWidgets('Optional access intro reads as body text', (tester) async {
    final flow = OnboardingController(_EmptyStore());
    addTearDown(flow.dispose);
    await _show(tester, PermissionEducation(flow: flow));
    final style = tester
        .renderObject<RenderParagraph>(
          find.textContaining('No permissions are needed now'),
        )
        .text
        .style!;
    expect(style.fontFamily, 'Inter');
    expect(style.fontSize, 15);
  });
}
