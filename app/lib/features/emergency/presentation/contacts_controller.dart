import '../../../core/storage/stored_value.dart';
import '../../../core/storage/text_store.dart';
import '../domain/personal_contact.dart';

class ContactsController extends StoredValue<List<PersonalContact>> {
  ContactsController(TextStore store) : super(store, const []);

  static const key = 'emergency.contacts';

  @override
  List<PersonalContact> decode(Object? json) => [
    for (final contact in json! as List<Object?>)
      PersonalContact.fromJson((contact! as Map).cast()),
  ];

  @override
  Object? encode(List<PersonalContact> value) => [
    for (final contact in value) contact.toJson(),
  ];

  void add(PersonalContact contact) => update([...value, contact]);

  void remove(PersonalContact contact) => update([
    for (final other in value)
      if (!identical(other, contact)) other,
  ]);
}
