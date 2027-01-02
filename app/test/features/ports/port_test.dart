import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/core/money/money.dart';
import 'package:navyrix/features/ports/data/port_currency.dart';
import 'package:navyrix/features/ports/domain/port.dart';
import 'package:navyrix/features/ports/domain/nearest_port.dart';
import 'package:latlong2/latlong.dart';
import 'package:navyrix/features/ports/data/port_directory.dart';

void main() {
  test('WPI number, name variants and LOCODE return the right terminals', () {
    expect(searchPorts('deendayal').single.code, 'INIXY');
    expect(searchPorts('Annapolis US ANP').single.wpiNumber, 8225);
    expect(
      searchPorts('wpi 46135').map((p) => p.locode),
      unorderedEquals(['NGLKK', 'NGESC']),
    );
    expect(searchPorts('48277'), hasLength(2));
    expect(searchPorts('ISSEY'), hasLength(1));
    expect(searchPorts('is sey').single.wpiNumber, 400);
    expect(searchPorts('wpi 400').single.locode, 'ISSEY');
    expect(searchPorts('Seydisfjordur').single.wpiNumber, 400);
    expect(searchPorts('IN KOC').map((p) => p.code), contains('INCOK'));
    expect(searchPorts('Bombay').map((p) => p.code), contains('INBOM'));
    expect(searchPorts('SGKEP').single.code, 'SGSIN');
    expect(portsByCode['CNSHG']!.wpiNumber, isNull);
    expect(searchPorts('CNSGH').single.wpiNumber, 59970);
    expect(nearestPort(const LatLng(38.983333, -76.483333))!.wpiNumber, 8225);
  });

  test('Country is independent of missing or incorrect LOCODE prefixes', () {
    expect(portsByCode['WPI-3770']!.countryCode, 'CA');
    expect(portsByCode['WPI-3770']!.locode, isNull);
    expect(portsByCode['WPI-8680']!.countryCode, 'US');
    expect(portsByCode['WPI-11380']!.countryCode, 'BL');
    expect(portsByCode['WPI-63130']!.offsetAt(DateTime.utc(2027)), isNull);
  });

  test('Every imported facility distinguishes unknown from no', () {
    final mumbai = portsByCode['INBOM']!;
    expect(mumbai.wpiNumber, 48840);
    expect(mumbai.offers(PortService.medical), isTrue);
    expect(portsByCode['WPI-46135-NGLKK']!.offers(PortService.medical), isNull);
    expect(portsByCode['WPI-46135-NGESC']!.offers(PortService.water), isFalse);
    for (final port in portDirectory) {
      for (final service in PortService.values) {
        port.offers(service);
      }
    }
  });

  test('Unique identities, valid positions and supported time and currency lookups', () {
    expect(portsByCode, hasLength(portDirectory.length));
    expect(portDirectory.where((p) => p.wpiNumber != null), hasLength(3808));
    expect(portDirectory.map((p) => p.countryCode).toSet(), hasLength(194));
    for (final port in portDirectory) {
      expect(port.latitude.abs(), lessThanOrEqualTo(90));
      expect(port.longitude.abs(), lessThanOrEqualTo(180));
      if (port.zone != null || !port.code.startsWith('WPI-')) {
        expect(
          port.offsetAt(DateTime.utc(2027)),
          isNotNull,
          reason: '${port.name} ${port.zone}',
        );
      }
      if (portCurrency(port) != null || !port.code.startsWith('WPI-')) {
        expect(
          currencyDecimals,
          contains(portCurrency(port)),
          reason: port.name,
        );
      }
      if (port.locode case final code?) {
        expect(code, startsWith(port.countryCode));
      }
    }
  });

  test('daylight saving follows the date', () {
    final london = portDirectory.firstWhere((port) => port.code == 'GBSOU');
    expect(london.offsetAt(DateTime.utc(2027)), Duration.zero);
    expect(london.offsetAt(DateTime.utc(2027, 7)), const Duration(hours: 1));
  });

  test('search reads the name, country and code', () {
    List<String> find(String text) => [
      for (final port in searchPorts(text)) port.code,
    ];
    expect(find('kochi'), containsAll(['INCOK', 'WPI-61970']));
    expect(find('sgsin'), ['SGSIN']);
    expect(find('india chennai'), ['INMAA']);
    expect(find('atlantis'), isEmpty);
  });
}
