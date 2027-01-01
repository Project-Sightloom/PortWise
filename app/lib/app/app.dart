import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import '../core/theme/theme_scope.dart';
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
    if (settings == null) return _app(themeMode);
    return ThemeScope(
      controller: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, child) => _app(settings.mode),
      ),
    );
  }

  Widget _app(ThemeMode mode) => MaterialApp(
    title: 'PortWise',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.day,
    darkTheme: AppTheme.night,
    themeMode: mode,
    onGenerateRoute: AppRouter.generate,
  );
}
