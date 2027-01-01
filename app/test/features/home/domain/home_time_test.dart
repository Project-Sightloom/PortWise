import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/home/domain/greeting.dart';
import 'package:navyrix/features/home/domain/port_time.dart';

void main() {
  test('Greeting follows the phone clock at every boundary', () {
    for (final (hour, minute, period) in const [
      (4, 59, GreetingPeriod.night),
      (5, 0, GreetingPeriod.morning),
      (11, 59, GreetingPeriod.morning),
      (12, 0, GreetingPeriod.afternoon),
      (16, 59, GreetingPeriod.afternoon),
      (17, 0, GreetingPeriod.evening),
      (20, 59, GreetingPeriod.evening),
      (21, 0, GreetingPeriod.night),
      (0, 0, GreetingPeriod.night),
    ]) {
      expect(
        greetingFor(DateTime(2027, 1, 1, hour, minute)),
        period,
        reason: '$hour:$minute',
      );
    }
  });

  test('Port time ignores the phone zone and crosses midnight', () {
    final utc = DateTime.utc(2026, 12, 31, 20, 45);
    const india = Duration(hours: 5, minutes: 30);
    expect(portLocalTime(utc, india), DateTime.utc(2027, 1, 1, 2, 15));
    expect(
      portLocalTime(utc.toLocal(), india),
      DateTime.utc(2027, 1, 1, 2, 15),
    );
    expect(
      portLocalTime(utc, const Duration(hours: -9, minutes: -30)),
      DateTime.utc(2026, 12, 31, 11, 15),
    );
  });

  test('Offsets are written with sign, hours and minutes', () {
    expect(formatUtcOffset(const Duration(hours: 5, minutes: 30)), 'UTC+05:30');
    expect(formatUtcOffset(const Duration(hours: -3)), 'UTC-03:00');
    expect(
      formatUtcOffset(const Duration(hours: -9, minutes: -30)),
      'UTC-09:30',
    );
    expect(formatUtcOffset(Duration.zero), 'UTC+00:00');
  });
}
