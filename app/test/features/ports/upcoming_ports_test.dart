import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/core/storage/text_store.dart';
import 'package:navyrix/features/explore/data/place_loader.dart';
import 'package:navyrix/features/explore/domain/explore_picks.dart';
import 'package:navyrix/features/explore/presentation/explore_screen.dart';
import 'package:navyrix/features/ports/data/port_directory.dart';
import 'package:navyrix/features/ports/presentation/port_scope.dart';
import 'package:navyrix/features/ports/presentation/upcoming_ports.dart';
import 'package:navyrix/features/ports/presentation/port_choice.dart';
import 'package:navyrix/features/trip/data/trip_store.dart';
import 'package:navyrix/features/trip/presentation/trip_controller.dart';
import 'package:navyrix/features/trip/presentation/trip_setup_screen.dart';
import 'package:navyrix/l10n/app_localizations.dart';

class _Storage implements TextStore {
  _Storage([this.value]);
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String text) async {
    value = text;
  }
}

void main() {
  testWidgets(
    'A restored WPI terminal has its own facilities without sample places',
    (tester) async {
      // Resolve the actual offline asset outside the widget test's fake clock.
      await tester.runAsync(loadPlacesDirectory);
      final store = _Storage();
      final choice = PortChoice(store);
      addTearDown(choice.dispose);
      await tester.pump();
      choice.choose(portsByCode['WPI-46135-NGLKK']!);
      final reopened = PortChoice(store);
      final picks = ExplorePicks();
      addTearDown(reopened.dispose);
      addTearDown(picks.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PortScope(
            choice: reopened,
            child: ExploreScreen(picks: picks, visible: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(reopened.value?.name, 'Lekki');
      expect(find.textContaining('NGLKK · WPI 46135'), findsOneWidget);
      expect(find.text('Port facilities'), findsOneWidget);
      expect(find.text('Not known'), findsNWidgets(10));
      expect(find.text('Yes'), findsNWidgets(2));
      expect(find.text('Escravos Oil Terminal'), findsNothing);
    },
  );

  testWidgets('The initial map centre for a WPI site is not a ship position', (
    tester,
  ) async {
    final choice = PortChoice(_Storage('"WPI-3770"'));
    final picks = ExplorePicks();
    final trips = TripController(TripPreferences(store: _Storage()));
    addTearDown(choice.dispose);
    addTearDown(picks.dispose);
    addTearDown(trips.dispose);
    LatLng? centre;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TripSetupScreen(
          controller: trips,
          picks: picks,
          places: const [],
          port: choice,
        ),
        onGenerateRoute: (settings) {
          final args = settings.arguments as (void Function(LatLng), LatLng?);
          centre = args.$2;
          return MaterialPageRoute<void>(
            builder: (_) => const SizedBox.shrink(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ship position set'), findsNothing);
    await tester.tap(find.text('Pick on map'));
    await tester.pumpAndSettle();
    expect(centre, const LatLng(45.266667, -81.666667));
  });

  testWidgets(
    'Upcoming ports keep their order across restarts without changing the current port',
    (tester) async {
      final store = _Storage();
      final choice = PortChoice(_Storage('"INBOM"'));
      final ports = UpcomingPorts(store);
      addTearDown(choice.dispose);
      addTearDown(ports.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: UpcomingPortCard(choice: choice, ports: ports),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(ports.value, isEmpty);
      await tester.tap(find.text('Add a port'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'SGSIN');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Singapore'));
      await tester.pumpAndSettle();
      expect(choice.value?.code, 'INBOM');
      await tester.tap(find.byTooltip('Add a port'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'LKCMB');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Colombo'));
      await tester.pumpAndSettle();
      final reopened = UpcomingPorts(store);
      addTearDown(reopened.dispose);
      await tester.pumpAndSettle();
      expect(reopened.value.map((p) => p.code), ['SGSIN', 'LKCMB']);
      reopened.remove(reopened.value.first);
      expect(store.value, '["LKCMB"]');
      expect(choice.value?.code, 'INBOM');
    },
  );
}
