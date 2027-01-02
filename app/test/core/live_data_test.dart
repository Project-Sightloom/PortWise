import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/core/data/live_data.dart';
import 'package:navyrix/core/net/fetch_json.dart';
import 'package:navyrix/core/storage/text_store.dart';

class _Memory implements TextStore {
  String? text;

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(String value) async => text = value;
}

void main() {
  late DateTime now;
  late _Memory store;
  late List<String> calls;
  late Future<int> Function() first;
  late Future<int> Function() second;

  LiveData<String, int> build() => LiveData(
    store: store,
    maxAge: const Duration(minutes: 30),
    keyOf: (query) => query,
    encode: (value) => value,
    decode: (json) => json! as int,
    clock: () => now,
    sources: [
      DataSource(
        name: 'first',
        link: 'https://a.example',
        fetch: (query) {
          calls.add('first $query');
          return first();
        },
      ),
      DataSource(
        name: 'second',
        link: 'https://b.example',
        fetch: (query) {
          calls.add('second $query');
          return second();
        },
      ),
    ],
  );

  setUp(() {
    now = DateTime.utc(2027, 1, 2, 12);
    store = _Memory();
    calls = [];
    first = () async => 1;
    second = () async => 2;
  });

  test(
    'a fresh saved answer is not fetched again, even after a restart',
    () async {
      await build().read('a');
      now = now.add(const Duration(minutes: 29));
      final again = await build().read('a');
      expect(again.value, 1);
      expect(again.fetchedAt, DateTime.utc(2027, 1, 2, 12));
      expect(calls, ['first a']);
    },
  );

  test('callers at the same time share one request', () async {
    final data = build();
    await Future.wait([data.read('a'), data.read('a')]);
    expect(calls, ['first a']);
  });

  test('the second source answers when the first fails', () async {
    first = () => Future.error(const FetchFailure(500));
    final reading = await build().read('a');
    expect(reading.value, 2);
    expect(reading.source, 'second');
  });

  test('a source that refuses is left alone for an hour', () async {
    first = () => Future.error(const FetchFailure(429));
    final data = build();
    await data.read('a');
    now = now.add(const Duration(minutes: 59));
    await data.read('b');
    expect(calls, ['first a', 'second a', 'second b']);
    now = now.add(const Duration(minutes: 2));
    await data.read('c');
    expect(calls.skip(3), ['first c', 'second c']);
  });

  test('without internet the old answer is given and marked stale', () async {
    final data = build();
    await data.read('a');
    now = now.add(const Duration(hours: 5));
    first = second = () => Future.error(Exception('offline'));
    final reading = await data.read('a');
    expect(reading.value, 1);
    expect(data.isStale(reading), isTrue);
    // A lost connection does not pause the sources.
    first = () async => 3;
    expect((await data.read('a')).value, 3);
  });

  test('nothing saved and nothing reachable is an error, not a value', () {
    first = second = () => Future.error(Exception('offline'));
    expect(build().read('a'), throwsA(isA<DataUnavailable>()));
  });

  test('an unreadable copy is replaced', () async {
    store.text = 'broken';
    expect((await build().read('a')).value, 1);
    expect((await build().saved('a'))?.value, 1);
  });

  test('only the newest four answers are kept', () async {
    final data = build();
    for (final key in ['a', 'b', 'c', 'd', 'e']) {
      await data.read(key);
    }
    expect(await data.saved('a'), isNull);
    expect(await data.saved('b'), isNotNull);
  });
}
