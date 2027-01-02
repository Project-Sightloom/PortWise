import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/core/storage/text_store.dart';
import 'package:navyrix/features/saved/presentation/collections_controller.dart';

class _MemoryStore implements TextStore {
  _MemoryStore([this.text]);

  String? text;

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(String value) async => text = value;
}

void main() {
  test('collections hold ids and survive a restart', () async {
    final store = _MemoryStore();
    final first = CollectionsController(store);
    await Future<void>.delayed(Duration.zero);
    first
      ..create(' Food ')
      ..create('Food')
      ..toggle('Food', 'cafe');
    await Future<void>.delayed(Duration.zero);

    final second = CollectionsController(store);
    await Future<void>.delayed(Duration.zero);
    expect(second.value, {
      'Food': {'cafe'},
    });
  });

  test('unreadable data is not overwritten', () async {
    final store = _MemoryStore('not json');
    final controller = CollectionsController(store);
    await Future<void>.delayed(Duration.zero);
    controller.create('Food');
    expect(controller.failed, isTrue);
    expect(store.text, 'not json');
  });
}
