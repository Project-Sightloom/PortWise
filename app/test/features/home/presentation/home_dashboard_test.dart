import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/features/home/presentation/home_screen.dart';
import 'package:navyrix/l10n/app_localizations.dart';
import 'package:navyrix/features/ports/data/port_directory.dart';
import 'package:navyrix/features/home/presentation/home_greeting.dart';

void main() {
  Widget app(DateTime Function() clock, {bool allowSample = true}) =>
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(clock: clock, allowSample: allowSample),
      );

  testWidgets('The first name and greeting follow the selected port clock', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeGreeting(
          clock: () => DateTime.utc(2027, 1, 2, 3, 30),
          name: 'Rahul Kumar',
          port: portDirectory.firstWhere((p) => p.code == 'SGSIN'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Rahul'), findsOneWidget);
  });

  testWidgets('Greeting changes when the phone clock passes noon', (
    tester,
  ) async {
    var now = DateTime(2027, 1, 1, 11, 59);
    await tester.pumpWidget(app(() => now));
    await tester.pumpAndSettle();
    expect(find.text('Good morning'), findsOneWidget);
    now = DateTime(2027, 1, 1, 12, 0);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Good afternoon'), findsOneWidget);
  });

  testWidgets('Sample port is labelled and shows its own local time', (
    tester,
  ) async {
    var now = DateTime.utc(2027, 1, 1, 6, 0);
    await tester.pumpWidget(app(() => now));
    await tester.pumpAndSettle();
    expect(find.text('Local time at port'), findsNothing);
    await tester.ensureVisible(find.text('Preview with sample port'));
    await tester.tap(find.text('Preview with sample port'));
    await tester.pumpAndSettle();
    expect(find.text('Kochi (sample)'), findsOneWidget);
    expect(
      find.text('Sample data, not real port information.'),
      findsOneWidget,
    );
    expect(find.text('Verified'), findsNothing);
    expect(find.text('11:30'), findsOneWidget);
    expect(find.text('UTC+05:30'), findsOneWidget);
    now = DateTime.utc(2027, 1, 1, 6, 1);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('11:31'), findsOneWidget);
  });

  testWidgets('Release style Home offers no sample data', (tester) async {
    await tester.pumpWidget(app(DateTime.now, allowSample: false));
    await tester.pumpAndSettle();
    expect(find.text('Preview with sample port'), findsNothing);
  });

  testWidgets('Refreshing saved data updates the checked time', (tester) async {
    var now = DateTime(2027, 1, 1, 9, 5);
    await tester.pumpWidget(app(() => now));
    await tester.pumpAndSettle();
    expect(find.text('Saved data checked at 09:05'), findsOneWidget);
    now = DateTime(2027, 1, 1, 9, 7);
    await tester.tap(find.byTooltip('Refresh saved data'));
    await tester.pumpAndSettle();
    expect(find.text('Saved data checked at 09:07'), findsOneWidget);
  });
}
