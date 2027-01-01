import 'package:material_ui/material_ui.dart';

import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../core/theme/theme_scope.dart';
import '../features/account/account_controller.dart';
import '../features/onboarding/onboarding_controller.dart';
import '../l10n/app_localizations.dart';
import 'app_viewport.dart';
import 'router.dart';

class PortWiseApp extends StatelessWidget {
  const PortWiseApp({
    super.key,
    this.themeMode = ThemeMode.system,
    this.controller,
    this.onboarding,
    this.account,
  });

  final ThemeMode themeMode;
  final ThemeController? controller;
  final OnboardingController? onboarding;
  final AccountController? account;

  @override
  Widget build(BuildContext context) {
    final settings = controller;
    final app = ListenableBuilder(
      listenable: Listenable.merge([settings, onboarding]),
      builder: (context, child) => _app(context, settings?.mode ?? themeMode),
    );
    return settings == null ? app : ThemeScope(controller: settings, child: app);
  }

  Widget _app(BuildContext context, ThemeMode mode) {
    final reduced = AppMotion.reduced(context);
    final code = onboarding?.language;
    return MaterialApp(
      locale: code == null ? null : Locale(code),
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => AppViewport(child: child!),
      themeAnimationDuration: AppMotion.duration(context),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.day,
      darkTheme: AppTheme.night,
      themeMode: mode,
      onGenerateRoute: (settings) => AppRouter.generate(
        settings,
        reduceMotion: reduced,
        onboarding: onboarding,
        account: account,
      ),
    );
  }
}
