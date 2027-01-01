import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navyrix/app/router.dart';
import 'package:navyrix/core/data/local_read_result.dart';
import 'package:navyrix/features/home/data/port_local_store.dart';
import 'package:navyrix/features/home/data/port_repository.dart';
import 'package:navyrix/features/home/domain/port_summary.dart';
import 'package:navyrix/features/home/presentation/home_screen.dart';
import 'package:navyrix/l10n/app_localizations.dart';

class _Store implements PortLocalStore {
  final first = Completer<LocalReadResult<PortSummary>>();
  int reads = 0;

  @override
  Future<LocalReadResult<PortSummary>> readSelectedPort() async {
    if (++reads == 1) return first.future;
    return LocalData(
      const PortSummary(name: 'Test harbour'),
      source: 'Test package',
      verifiedAt: DateTime.utc(2026, 5, 23, 7, 3),
    );
  }
}

void main() {
  testWidgets('SOS during loading, then failure and successful local retry', (
    tester,
  ) async {
    final store = _Store();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateRoute: AppRouter.generate,
        home: HomeScreen(repository: PortRepository(store)),
      ),
    );
    expect(find.text('Reading local port information…'), findsOneWidget);
    await tester.tap(find.text('SOS'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Emergency help'), findsOneWidget);
    store.first.completeError(Exception('private details'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Could not read port data'), findsOneWidget);
    expect(find.textContaining('private details'), findsNothing);
    await tester.ensureVisible(find.text('Retry local read'));
    await tester.tap(find.text('Retry local read'));
    await tester.pumpAndSettle();
    expect(store.reads, 2);
    expect(find.text('Test harbour'), findsOneWidget);
    expect(find.text('Test package'), findsOneWidget);
    expect(find.text('2026-05-23 07:03:00 UTC'), findsOneWidget);
    expect(find.text('Retry local read'), findsNothing);
  });

  for (final code in ['hi', 'ar']) {
    testWidgets('Loaded port shows translated labels in $code', (tester) async {
      final store = _Store();
      final labels = lookupAppLocalizations(Locale(code));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeScreen(repository: PortRepository(store)),
        ),
      );
      store.first.complete(
        LocalData(
          const PortSummary(name: 'Test harbour'),
          source: 'Test package',
          verifiedAt: DateTime.utc(2026, 5, 23, 7, 3),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(labels.source), findsOneWidget);
      expect(find.text(labels.verified), findsOneWidget);
      expect(find.text('2026-05-23 07:03:00 UTC'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(HomeScreen))),
        code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }
}
