import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/features/emergency/data/emergency_lines.dart';
import 'package:navyrix/features/emergency/presentation/local_help.dart';
import 'package:navyrix/features/ports/data/port_directory.dart';
import 'package:navyrix/features/explore/data/place_loader.dart';
import 'package:navyrix/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'New WPI sites resolve to the published services in their own region',
    () {
      for (final (number, police, ambulance, fire) in [
        (55680, '911', '911', '911'),
        (50910, '000', '000', '000'),
        (45825, '117', '116', '118'),
        (45855, '117', '115', '18'),
        (45003, '112', '110', '113'),
      ]) {
        final country = searchPorts('WPI $number').single.countryCode;
        final line = emergencyLines[country];
        expect(
          (line?.police, line?.ambulance, line?.fire),
          (police, ambulance, fire),
          reason: country,
        );
      }
      expect(emergencyLines[portsByCode['WPI-46530']!.countryCode], isNull);
    },
  );
  test('Service numbers only contain dial digits and all entries have an HTTPS source', () {
    for (final row in emergencyLines.values) {
      expect(emergencySource(row).scheme, 'https');
      expect(emergencySource(row).host, isNotEmpty);
      final lines = [row.police, row.ambulance, row.fire].nonNulls;
      expect(lines, isNotEmpty);
      for (final line in lines) {
        expect(line, matches(RegExp(r'^\+?[0-9]{2,15}$')), reason: row.country);
      }
    }
    expect(emergencyLines['AX']!.fire, '112');
    expect(emergencyLines['GL']!.police, '701448');
    expect(emergencyLines['GL']!.ambulance, isNull);
    expect(emergencyRegions['SS'], 'South Sudan');
    expect(emergencyLines.containsKey('SS'), isFalse);
  });
  test('Every original port retains all services and offline places. WPI countries resolve separately', () async {
    final data = await loadPlacesDirectory();
    expect(data.map((p) => p.id).toSet(), hasLength(data.length));
    expect(data, hasLength(1384));
    final withPlaces = data.map((p) => p.id.split('/').first).toSet();
    expect(withPlaces, hasLength(155));
    for (final port in portDirectory) {
      expect(emergencyRegions, contains(port.countryCode));
      if (port.code.startsWith('WPI-')) continue;
      expect(withPlaces, contains(port.code));
      final line = emergencyLines[port.countryCode]!;
      for (final n in [line.ambulance, line.police, line.fire]) {
        expect(n, matches(RegExp(r'^\d{2,5}$')), reason: port.name);
      }
      final local = placesForPort(data, port.code);
      expect(local, isNotEmpty, reason: port.name);
      expect(
        local.every(
          (p) =>
              p.offline &&
              !p.sample &&
              p.latitude!.abs() <= 90 &&
              p.longitude!.abs() <= 180,
        ),
        isTrue,
      );
    }
  });
  testWidgets('Network suggestion, dialler, siren and country override', (
    tester,
  ) async {
    const channel = MethodChannel('portwise/emergency');
    final calls = <String>[];
    final audio = <bool>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'country') return 'in';
      audio.add(call.arguments as bool);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: LocalHelp(
              dial: (s) async {
                calls.add(s);
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('112'), findsNWidgets(3));
    if (kIsWeb) expect(find.text('Start siren'), findsNothing);
    for (final t in [
      if (!kIsWeb) ...['Start siren', 'Stop siren', 'Start siren'],
      'Police',
    ]) {
      await tester.tap(find.text(t));
      await tester.pumpAndSettle();
    }
    expect(calls, ['112']);
    expect(audio, kIsWeb ? isEmpty : [true, false, true, false]);
    await tester.tap(find.textContaining('India'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'SGSIN');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Singapore'));
    await tester.pumpAndSettle();
    expect(find.text('995'), findsNWidgets(2));
    expect(find.text('999'), findsOneWidget);
    expect(find.text('112'), findsNothing);
    await tester.tap(find.text('Singapore'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'WPI 3770');
    await tester.pumpAndSettle();
    expect(find.text('United Kingdom'), findsNothing);
    await tester.tap(find.text('Canada'));
    await tester.pumpAndSettle();
    expect(find.text('911'), findsNWidgets(3));
    await tester.tap(find.text('Canada'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'South Sudan');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'South Sudan'));
    await tester.pumpAndSettle();
    expect(find.text('995'), findsNothing);
    expect(find.textContaining('No verified number'), findsOneWidget);
    if (!kIsWeb) {
      await tester.tap(find.text('Start siren'));
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(audio, kIsWeb ? isEmpty : [true, false, true, false, true, false]);
  });
}
