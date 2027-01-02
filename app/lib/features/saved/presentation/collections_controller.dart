import '../../../core/storage/stored_value.dart';
import '../../../core/storage/text_store.dart';

/// Named groups of saved places and posts. A group holds ids, not copies.
class CollectionsController extends StoredValue<Map<String, Set<String>>> {
  CollectionsController(TextStore store) : super(store, const {});

  static const key = 'saved.collections';

  @override
  Map<String, Set<String>> decode(Object? json) => {
    for (final MapEntry(:key, :value)
        in (json! as Map<String, Object?>).entries)
      key: (value! as List<Object?>).cast<String>().toSet(),
  };

  @override
  Object? encode(Map<String, Set<String>> value) => {
    for (final MapEntry(:key, value: ids) in value.entries) key: ids.toList(),
  };

  /// Does nothing for a blank or already used name.
  void create(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || value.containsKey(trimmed)) return;
    update({...value, trimmed: <String>{}});
  }

  void delete(String name) => update({...value}..remove(name));

  void toggle(String name, String id) {
    final ids = value[name];
    if (ids == null) return;
    update({
      ...value,
      name: ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id},
    });
  }
}
