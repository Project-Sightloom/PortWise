import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/account_controller.dart';
import '../features/ar/presentation/ar_screen.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/admin/presentation/admin_screen.dart';
import '../features/community/data/community_server.dart';
import '../features/community/domain/post.dart';
import '../features/community/domain/post_draft.dart';
import '../features/community/presentation/draft_controller.dart';
import '../features/community/presentation/draft_screen.dart';
import '../features/community/presentation/post_screen.dart';
import '../features/currency/presentation/currency_screen.dart';
import '../features/emergency/presentation/emergency_screen.dart';
import '../features/explore/domain/place.dart';
import '../features/explore/domain/explore_picks.dart';
import '../features/explore/presentation/map_screen.dart';
import '../features/explore/presentation/place_details_screen.dart';
import '../features/help/presentation/help_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/legal/presentation/document_screen.dart';
import '../features/legal/presentation/licences_screen.dart';
import '../features/onboarding/onboarding_controller.dart';
import '../features/onboarding/presentation/launch_gate.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/ports/domain/port.dart';
import '../features/ports/presentation/port_choice.dart';
import '../features/ports/presentation/port_picker_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/main_shell.dart';
import '../features/translate/presentation/scan_screen.dart';
import '../features/translate/presentation/translator_screen.dart';
import '../features/trip/presentation/expense_screen.dart';
import '../features/trip/presentation/start_map_screen.dart';
import '../features/trip/presentation/trip_controller.dart';
import '../features/trip/presentation/trip_setup_screen.dart';
import '../features/weather/presentation/weather_screen.dart';

abstract final class AppRouter {
  static const emergency = '/emergency';
  static const help = '/help';
  static const place = '/place';
  static const port = '/port';
  static const weather = '/weather';
  static const currency = '/currency';
  static const map = '/map';
  static const tripSetup = '/trip-setup';
  static const startMap = '/start-map';
  static const expense = '/expense';
  static const translate = '/translate';
  static const scan = '/scan';
  static const ar = '/ar';
  static const draft = '/draft';
  static const post = '/post';
  static const admin = '/admin';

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
        if (arguments is! (List<Place>, ExplorePicks)) return null;
        screen = MapScreen(places: arguments.$1, picks: arguments.$2);
      case place:
        final arguments = settings.arguments;
        if (arguments is! (Place, ExplorePicks)) return null;
        screen = PlaceDetailsScreen(place: arguments.$1, picks: arguments.$2);
      case port:
        final arguments = settings.arguments;
        if (arguments is! PortChoice) return null;
        screen = PortPickerScreen(choice: arguments);
      case weather:
        final arguments = settings.arguments;
        if (arguments is! Port) return null;
        screen = WeatherScreen(port: arguments);
      case currency:
        final arguments = settings.arguments;
        if (arguments is! (String, String)) return null;
        screen = CurrencyScreen(from: arguments.$1, to: arguments.$2);
      case tripSetup:
        final arguments = settings.arguments;
        if (arguments
            is! (TripController, ExplorePicks, List<Place>, PortChoice?)) {
          return null;
        }
        screen = TripSetupScreen(
          controller: arguments.$1,
          picks: arguments.$2,
          places: arguments.$3,
          port: arguments.$4,
        );
      case startMap:
        final arguments = settings.arguments;
        if (arguments is! (ValueChanged<LatLng>, LatLng?)) return null;
        screen = StartMapScreen(onPicked: arguments.$1, near: arguments.$2);
      case expense:
        final arguments = settings.arguments;
        if (arguments is! TripController || arguments.active == null) {
          return null;
        }
        screen = ExpenseScreen(controller: arguments);
      case translate:
        screen = const TranslatorScreen();
      case scan:
        final arguments = settings.arguments;
        if (arguments is! ValueChanged<String>) return null;
        screen = ScanScreen(onText: arguments);
      case ar:
        final arguments = settings.arguments;
        if (arguments is! (List<Place>, ExplorePicks)) return null;
        screen = ArScreen(places: arguments.$1, picks: arguments.$2);
      case draft:
        final arguments = settings.arguments;
        if (arguments is! (DraftController, PostDraft?, CommunityServer)) {
          return null;
        }
        screen = DraftScreen(
          controller: arguments.$1,
          draft: arguments.$2,
          server: arguments.$3,
        );
      case post:
        final arguments = settings.arguments;
        if (arguments is! (Post, CommunityServer)) return null;
        screen = PostScreen(post: arguments.$1, server: arguments.$2);
      case admin:
        final arguments = settings.arguments;
        if (arguments is! List<String>) return null;
        screen = AdminScreen(roles: arguments);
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
