import '../../../core/storage/stored_value.dart';
import '../../../core/storage/text_store.dart';
import '../domain/post_draft.dart';

/// Post drafts, newest first.
class DraftController extends StoredValue<List<PostDraft>> {
  DraftController(TextStore store) : super(store, const []);

  static const key = 'community.drafts';

  @override
  List<PostDraft> decode(Object? json) => [
    for (final draft in json! as List<Object?>)
      PostDraft.fromJson((draft! as Map).cast()),
  ];

  @override
  Object? encode(List<PostDraft> value) => [
    for (final draft in value) draft.toJson(),
  ];

  /// Adds a draft or replaces the one with the same id.
  void save(PostDraft draft) => update([
    draft,
    for (final other in value)
      if (other.id != draft.id) other,
  ]);

  void remove(String id) => update([
    for (final draft in value)
      if (draft.id != id) draft,
  ]);
}
