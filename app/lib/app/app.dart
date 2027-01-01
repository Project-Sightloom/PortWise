import 'package:material_ui/material_ui.dart';

import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../core/theme/theme_scope.dart';
import '../l10n/app_localizations.dart';
import 'app_viewport.dart';
import 'router.dart';

class PortWiseApp extends StatelessWidget {
  const PortWiseApp({
    super.key,
    this.themeMode = ThemeMode.system,
    this.controller,
  });

  final ThemeMode themeMode;
  final ThemeController? controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller;
    if (settings == null) return _app(context, themeMode);
    return ThemeScope(
      controller: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, child) => _app(context, settings.mode),
      ),
    );
  }

  Widget _app(BuildContext context, ThemeMode mode) {
    final reduced = AppMotion.reduced(context);
    return MaterialApp(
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
      ),
    );
  }
}
