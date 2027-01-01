import 'package:material_ui/material_ui.dart';

import '../features/account/account_controller.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/emergency/presentation/emergency_screen.dart';
import '../features/explore/domain/place.dart';
import '../features/explore/domain/trip_selection.dart';
import '../features/explore/presentation/map_screen.dart';
import '../features/explore/presentation/place_details_screen.dart';
import '../features/help/presentation/help_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/legal/presentation/document_screen.dart';
import '../features/legal/presentation/licences_screen.dart';
import '../features/onboarding/onboarding_controller.dart';
import '../features/onboarding/presentation/launch_gate.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/main_shell.dart';

abstract final class AppRouter {
  static const emergency = '/emergency';
  static const help = '/help';
  static const place = '/place';
  static const map = '/map';

  static const privacy = '/privacy';
  static const terms = '/terms';
  static const licences = '/licences';
  static const accountPage = '/account';
  static const settingsPage = '/settings';
  static const arrival = '/arrival';

  static Route<void>? generate(
    RouteSettings settings, {
    bool reduceMotion = false,
    OnboardingController? onboarding,
    AccountController? account,
  }) {
    final Widget screen;
    switch (settings.name) {
      case '/':
        screen = onboarding == null
            ? const MainShell(home: HomeScreen())
            : LaunchGate(flow: onboarding, account: account);
      case privacy:
        screen = const DocumentScreen(privacy: true);
      case terms:
        screen = const DocumentScreen(privacy: false);
      case licences:
        screen = const LicencesScreen();
      case arrival:
        screen = const SplashScreen(preview: true);
      case accountPage:
        if (account == null || onboarding?.step != LaunchStep.home) return null;
        screen = AccountScreen(account: account);
      case settingsPage:
        if (onboarding == null || onboarding.step != LaunchStep.home) {
          return null;
        }
        screen = SettingsScreen(flow: onboarding, account: account);
      case emergency:
        screen = const EmergencyScreen();
      case help:
        screen = const HelpScreen();
      case map:
        final arguments = settings.arguments;
        if (arguments is! (List<Place>, TripSelection)) return null;
        screen = MapScreen(places: arguments.$1, trip: arguments.$2);
      case place:
        final arguments = settings.arguments;
        if (arguments is! (Place, TripSelection)) return null;
        screen = PlaceDetailsScreen(place: arguments.$1, trip: arguments.$2);
      default:
        return null;
    }
    if (reduceMotion) {
      return PageRouteBuilder<void>(
        settings: settings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondaryAnimation) => screen,
      );
    }
    return MaterialPageRoute<void>(settings: settings, builder: (_) => screen);
  }
}
