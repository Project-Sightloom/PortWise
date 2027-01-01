import 'package:material_ui/material_ui.dart';

import '../features/emergency/presentation/emergency_screen.dart';
import '../features/home/presentation/home_screen.dart';

abstract final class AppRouter {
  static const emergency = '/emergency';

  static Route<void>? generate(RouteSettings settings) {
    final Widget screen;
    switch (settings.name) {
      case '/':
        screen = const HomeScreen();
      case emergency:
        screen = const EmergencyScreen();
      default:
        return null;
    }
    return MaterialPageRoute<void>(settings: settings, builder: (_) => screen);
  }
}
