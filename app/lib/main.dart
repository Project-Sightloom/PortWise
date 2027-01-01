import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/theme/font_licenses.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/theme_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final preferences = ThemePreferences();
  var mode = ThemeMode.system;
  try {
    mode = await preferences.read().timeout(const Duration(seconds: 2));
  } on Exception {
    // Appearance storage must not prevent offline launch or emergency access.
  }
  runApp(PortWiseApp(
    controller: ThemeController(mode: mode, save: preferences.write),
  ));
}
