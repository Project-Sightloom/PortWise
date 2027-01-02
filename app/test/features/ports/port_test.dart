import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/core/money/money.dart';
import 'package:navyrix/features/ports/data/port_currency.dart';
import 'package:navyrix/features/ports/data/port_directory.dart';

void main() {
  test('codes are unique and every time zone is known', () {
    final codes = {for (final port in portDirectory) port.code};
    expect(codes.length, portDirectory.length);
    for (final port in portDirectory) {
      expect(port.offsetAt(DateTime.utc(2027)), isNotNull, reason: port.name);
    }
  });

  test('every port has a position and money the app can convert', () {
    for (final port in portDirectory) {
      expect(port.latitude.abs(), lessThanOrEqualTo(90), reason: port.name);
      expect(port.longitude.abs(), lessThanOrEqualTo(180), reason: port.name);
      expect(currencyDecimals, contains(portCurrency(port)), reason: port.name);
    }
  });

  test('daylight saving follows the date', () {
    final london = portDirectory.firstWhere((port) => port.code == 'GBSOU');
    expect(london.offsetAt(DateTime.utc(2027)), Duration.zero);
    expect(london.offsetAt(DateTime.utc(2027, 7)), const Duration(hours: 1));
  });

  test('search reads the name, country and code', () {
    List<String> find(String text) => [
      for (final port in portDirectory)
        if (port.matches(text)) port.code,
    ];
    expect(find('kochi'), ['INCOK']);
    expect(find('sgsin'), ['SGSIN']);
    expect(find('india chennai'), ['INMAA']);
    expect(find('atlantis'), isEmpty);
  });
}
