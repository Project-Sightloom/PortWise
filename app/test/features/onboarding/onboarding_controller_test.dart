import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/onboarding/data/onboarding_repository.dart';
import 'package:navyrix/features/onboarding/domain/onboarding_state.dart';
import 'package:navyrix/features/onboarding/onboarding_controller.dart';

class _Memory implements OnboardingRepository {
  String? record;
  bool unavailable = false;

  @override
  Future<String?> read() async => record;

  @override
  Future<void> clear() async {
    record = null;
  }

  @override
  Future<void> save(String value) async {
    if (unavailable) throw Exception('Storage unavailable');
    record = value;
  }
}

void main() {
  test('Fresh install, guest completion, restore and revised notice', () async {
    final store = _Memory();
    final first = OnboardingController(store);
    addTearDown(first.dispose);
    await first.restore();
    expect(first.step, LaunchStep.review);
    first.setLanguage('hi');
    first.acknowledge();
    expect(first.step, LaunchStep.permissions);
    expect(store.record, isNull);
    first.welcome();
    await first.finish(currency: 'INR', role: 'seafarer');
    expect(first.step, LaunchStep.home);

    final next = OnboardingController(store);
    addTearDown(next.dispose);
    await next.restore();
    expect(next.step, LaunchStep.home);
    expect(next.preferences.language, 'hi');
    expect(next.preferences.currency, 'INR');
    final outdated = OnboardingState.decode(
      store.record!.replaceFirst('"terms":${OnboardingState.termsVersion}', '"terms":0'),
    );
    expect(outdated.current, isFalse);
    expect(outdated.currency, 'INR');
    expect(await next.clearGuest(), isTrue);
    expect(next.step, LaunchStep.review);
    expect(next.language, isNull);
    expect(store.record, isNull);
  });

  test('Malformed records cannot bypass the notice', () {
    for (final raw in [null, '[]', 'broken', '{}', '{"terms":1}']) {
      expect(OnboardingState.decode(raw).current, isFalse);
    }
  });

  test('Failed write permits only the current session', () async {
    final store = _Memory()..unavailable = true;
    final flow = OnboardingController(store);
    addTearDown(flow.dispose);
    await flow.restore();
    await flow.finish();
    expect(flow.step, LaunchStep.review);
    flow.acknowledge();
    flow.welcome();
    await flow.finish();
    expect(flow.step, LaunchStep.home);
    expect(flow.sessionOnly, isTrue);
    expect(store.record, isNull);
  });
}
