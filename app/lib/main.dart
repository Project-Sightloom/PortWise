import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/theme/font_licenses.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/theme_preferences.dart';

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
  final mode = await preferences.read();
  runApp(
    PortWiseApp(
      controller: ThemeController(mode: mode, save: preferences.write),
    ),
  );
}
