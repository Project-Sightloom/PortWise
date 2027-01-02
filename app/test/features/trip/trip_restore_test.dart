import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:navyrix/core/storage/text_store.dart';
import 'package:navyrix/features/trip/data/trip_store.dart';
import 'package:navyrix/features/trip/domain/trip.dart';
import 'package:navyrix/features/trip/domain/trip_stop.dart';
import 'package:navyrix/features/trip/domain/expense.dart';

class _Memory implements TextStore {
  String? text;
  @override
  Future<String?> read() async => text;
  @override
  Future<void> write(String text) async {
    this.text = text;
  }
}

void main() {
  test('Preserve preview history privately while keeping user stops and spending accessible', () async {
    final store = _Memory();
    final now = DateTime.utc(2027);
    const demo = TripStop(id: 'museum', name: 'Demo', sample: true);
    const actual = TripStop(id: 'SGSIN/123', name: 'Personal');
    final preview = Trip(
      id: 'old',
      ship: const LatLng(1, 103),
      allAboard: now,
      stops: const [demo],
    );
    final mixed = Trip(
      id: 'user',
      ship: preview.ship,
      allAboard: now,
      stops: const [demo, actual],
    );
    final paid = preview.copyWith(
      expenses: [
        Expense(
          id: 'receipt',
          category: ExpenseCategory.food,
          amountMinor: 600,
          currency: 'INR',
          payer: me,
          shares: const {me: 600},
          at: now,
        ),
      ],
    );
    await TripPreferences(store: store)
        .write((active: preview, history: [mixed, paid]));
    final restarted = TripPreferences(store: store);
    final read = await restarted.read();
    expect(read.active, isNull);
    expect(read.history.first.stops.last.name, actual.name);
    expect(read.history.last.expenses.single.amountMinor, 600);
    await restarted.write(read);
    expect(jsonDecode(store.text!)['previews'], [preview.toJson()]);
    expect((await TripPreferences(store: store).read()).history, hasLength(2));
  });
}
