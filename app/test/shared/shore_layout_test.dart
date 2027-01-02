import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/core/theme/app_theme.dart';
import 'package:navyrix/features/admin/data/admin_server.dart';
import 'package:navyrix/features/admin/data/second_factor.dart';
import 'package:navyrix/features/admin/presentation/admin_screen.dart';
import 'package:navyrix/features/community/presentation/community_screen.dart';
import 'package:navyrix/features/community/presentation/draft_controller.dart';
import 'package:navyrix/core/storage/text_store.dart';
import 'package:navyrix/features/emergency/presentation/local_help.dart';
import 'package:navyrix/features/admin/presentation/role_manager.dart';
import 'package:navyrix/features/explore/domain/explore_picks.dart';
import 'package:navyrix/features/explore/domain/place.dart';
import 'package:navyrix/features/explore/presentation/explore_screen.dart';
import 'package:navyrix/features/onboarding/data/onboarding_repository.dart';
import 'package:navyrix/features/onboarding/onboarding_controller.dart';
import 'package:navyrix/features/ports/data/port_directory.dart';
import 'package:navyrix/features/ports/presentation/port_facts.dart';
import 'package:navyrix/features/settings/presentation/settings_screen.dart';
import 'package:navyrix/features/trip/data/trip_store.dart';
import 'package:navyrix/features/trip/domain/trip.dart';
import 'package:navyrix/features/trip/presentation/expense_screen.dart';
import 'package:navyrix/features/trip/presentation/trip_controller.dart';
import 'package:navyrix/features/trip/presentation/trip_setup_screen.dart';
import 'package:navyrix/l10n/app_localizations.dart';
import 'package:navyrix/shared/widgets/section_card.dart';

class _Trips implements TripStore {
  @override
  Future<SavedTrips> read() async => (active: null, history: <Trip>[]);
  @override
  Future<void> write(SavedTrips trips) async {}
}

class _Admin extends AdminServer {
  @override
  Future<List<AdminRow>> run(
    String operation, [
    Map<String, Object?> fields = const {},
  ]) async => [
    {
      'email': 'long-name-for-the-moderator@example.invalid',
      'role': 'moderator',
    },
  ];
}

class _Factor extends SecondFactor {
  @override
  bool get passed => true;
  @override
  Future<({String factor, String? setupKey})> prepare() async =>
      (factor: 'test', setupKey: null);
  @override
  Future<void> verify(String factor, String code) async {
    expect(code, '123456');
  }
}

void main() {
  testWidgets('Restored admin session still needs a fresh challenge on entry', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.day,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AdminScreen(
          roles: const ['owner'],
          server: _Admin(),
          factor: _Factor(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RoleManager), findsNothing);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.byType(RoleManager), findsOneWidget);
  });

  for (final lang in ['en', 'hi', 'ar']) {
    testWidgets('Narrow phone with enlarged text • $lang', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      final trips = TripController(_Trips());
      final picks = ExplorePicks();
      final flow = OnboardingController(LocalOnboardingRepository());
      addTearDown(trips.dispose);
      addTearDown(picks.dispose);
      addTearDown(flow.dispose);
      Future<void> show(Widget view) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(lang),
            theme: lang == 'en' ? AppTheme.day : AppTheme.night,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.6)),
              child: child!,
            ),
            home: view,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${view.runtimeType}');
      }

      await show(
        TripSetupScreen(controller: trips, picks: picks, places: const []),
      );
      final cards = tester.widgetList(find.byType(SectionCard)).toList();
      expect(cards.length, greaterThan(4));
      for (var i = 1; i < cards.length; i++) {
        expect(
          tester.getRect(find.byWidget(cards[i - 1])).bottom,
          lessThanOrEqualTo(tester.getRect(find.byWidget(cards[i])).top),
        );
      }
      trips.start(
        Trip(
          id: 'trial',
          ship: const LatLng(19, 72),
          allAboard: DateTime.utc(2030),
          stops: const [],
          people: const [me, 'Long name for a fellow traveller'],
        ),
      );
      await show(ExpenseScreen(controller: trips));
      await show(SettingsScreen(flow: flow));
      await show(
        Scaffold(
          body: SingleChildScrollView(
            child: PortFacts(port: portsByCode['INBOM']!, expanded: true),
          ),
        ),
      );
      expect(find.textContaining('WPI 48840'), findsOneWidget);
      final drafts = DraftController(PreferencesTextStore('drafts'));
      addTearDown(drafts.dispose);
      await show(
        CommunityScreen(
          savedPosts: picks.saved,
          drafts: drafts,
          load: () async => const [],
        ),
      );
      await show(
        const Scaffold(body: SingleChildScrollView(child: LocalHelp())),
      );
      await show(
        Scaffold(
          body: SingleChildScrollView(child: RoleManager(server: _Admin())),
        ),
      );
      await show(
        ExploreScreen(
          picks: picks,
          visible: false,
          load: () async => const [
            Place(
              id: 'one',
              name: 'A long museum name in the harbour',
              category: PlaceCategory.attraction,
            ),
          ],
        ),
      );
    });
  }
}
