import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/emergency/domain/personal_contact.dart';
import 'package:navyrix/features/trip/domain/return_reminders.dart';

void main() {
  test('18:00 all aboard, 60 min buffer, 45 min back gives 16:15', () {
    final departure = departureFor(DateTime.utc(2027, 1, 1, 18), 60, 45);
    expect(departure, DateTime.utc(2027, 1, 1, 16, 15));
    expect(
      returnReminders(
        departure,
        DateTime.utc(2027, 1, 1, 12),
      ).map((r) => '${r.at.hour}:${r.at.minute}'),
      ['15:15', '15:45', '16:0', '16:15'],
    );
    expect(returnReminders(departure, DateTime.utc(2027, 1, 1, 16)).length, 1);
  });

  test('only diallable numbers are accepted', () {
    expect(PersonalContact.clean('+91 (98) 765-43210'), '+919876543210');
    expect(PersonalContact.clean('*#06#'), isNull);
    expect(PersonalContact.clean('abc'), isNull);
  });
}
