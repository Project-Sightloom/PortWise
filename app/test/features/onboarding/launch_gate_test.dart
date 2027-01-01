import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/app.dart';
import 'package:navyrix/features/account/account_controller.dart';
import 'package:navyrix/features/onboarding/data/onboarding_repository.dart';
import 'package:navyrix/features/onboarding/onboarding_controller.dart';
import 'package:navyrix/features/onboarding/presentation/splash_screen.dart';

class _GuestStore implements OnboardingRepository {
  String? data;

  @override
  Future<String?> read() async => data;

  @override
  Future<void> clear() async {
    data = null;
  }

  @override
  Future<void> save(String value) async {
    data = value;
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Read terms and open SOS without agreeing or writing', (
    tester,
  ) async {
    final store = _GuestStore();
    final flow = OnboardingController(store);
    addTearDown(flow.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(800, 600),
          disableAnimations: true,
        ),
        child: PortWiseApp(onboarding: flow),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    await flow.restore();
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    final next = find.widgetWithText(FilledButton, 'Continue');
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await _tap(tester, find.text('Terms & Conditions'));
    expect(find.text('Travel and emergencies'), findsOneWidget);
    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency help'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(flow.step, LaunchStep.review);
    expect(store.data, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Account entry keeps SOS and guest settings available', (
    tester,
  ) async {
    final store = _GuestStore();
    final flow = OnboardingController(store);
    final account = AccountController();
    addTearDown(flow.dispose);
    addTearDown(account.dispose);
    await flow.restore();
    flow.acknowledge();
    flow.welcome();
    await tester.pumpWidget(PortWiseApp(onboarding: flow, account: account));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Sign in or create an account'));
    expect(flow.step, LaunchStep.home);
    final guestRecord = store.data;
    expect(guestRecord, isNotNull);
    await tester.tap(find.text('SOS'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency help'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    if (account.canSample) {
      await _tap(tester, find.text('Sign in with sample account'));
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Rank category (optional)'), findsNothing);
      await tester.enterText(find.byType(TextFormField), 'Sample Crew');
      await _tap(tester, find.text('Save profile'));
      expect(find.text('Sample Crew'), findsOneWidget);
      await _tap(tester, find.text('Sign out'));
      expect(account.profile, isNull);
    }
    expect(store.data, guestRecord);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Guest skips preferences and returns directly to Home', (
    tester,
  ) async {
    final store = _GuestStore();
    final flow = OnboardingController(store);
    addTearDown(flow.dispose);
    await flow.restore();
    await tester.pumpWidget(PortWiseApp(onboarding: flow));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(CheckboxListTile).first);
    final next = find.widgetWithText(FilledButton, 'Continue');
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await _tap(tester, find.byType(CheckboxListTile).last);
    await _tap(tester, next);
    expect(find.text('Optional access'), findsOneWidget);
    await _tap(tester, next);
    await _tap(tester, find.text('Skip setup and enter as guest'));
    expect(find.text('Offline port guide'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Open Source Licences'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());

    final returning = OnboardingController(store);
    addTearDown(returning.dispose);
    await returning.restore();
    await tester.pumpWidget(PortWiseApp(onboarding: returning));
    await tester.pumpAndSettle();
    expect(find.text('Offline port guide'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
