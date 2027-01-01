import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/theme/font_licenses.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/theme_preferences.dart';
import 'features/account/account_controller.dart';
import 'features/onboarding/data/onboarding_repository.dart';
import 'features/onboarding/onboarding_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } on PlatformException {
      // Keep the platform insets if the system rejects this display mode.
    }
  }
  final preferences = ThemePreferences();
  final appearance = ThemeController(
    mode: ThemeMode.system,
    save: preferences.write,
  );
  final guest = OnboardingController(LocalOnboardingRepository());
  final account = AccountController();
  runApp(
    PortWiseApp(
      controller: appearance,
      onboarding: guest,
      account: account,
    ),
  );
  await Future.wait([
    appearance.restore(preferences.read),
    guest.restore(firstFrame: WidgetsBinding.instance.endOfFrame),
  ]);
  // Returning OAuth callbacks can arrive after an OS process restart.
  if (guest.step == LaunchStep.home) await account.connect();
}
