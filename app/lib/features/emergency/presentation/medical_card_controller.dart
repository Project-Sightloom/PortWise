import '../../../core/storage/stored_value.dart';
import '../../../core/storage/text_store.dart';

/// Optional details the user writes about themself, by field name.
class MedicalCardController extends StoredValue<Map<String, String>> {
  MedicalCardController(TextStore store) : super(store, const {});

  static const key = 'emergency.medical';

  @override
  Map<String, String> decode(Object? json) =>
      (json! as Map<String, Object?>).cast<String, String>();

  @override
  Object? encode(Map<String, String> value) => value;

  void save(Map<String, String> card) => update(card);
}
