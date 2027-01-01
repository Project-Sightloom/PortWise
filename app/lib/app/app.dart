import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class PortWiseApp extends StatelessWidget {
  const PortWiseApp({super.key, this.themeMode = ThemeMode.system});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PortWise',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.day,
    darkTheme: AppTheme.night,
    themeMode: themeMode,
    onGenerateRoute: AppRouter.generate,
  );
}
