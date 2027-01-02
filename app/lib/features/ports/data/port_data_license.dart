import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// The notice required by the source of the port names and positions.
void registerPortDataLicense() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Worldwide Maritime Ports Dataset',
    ], await rootBundle.loadString('assets/licenses/WorldPortData.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'NGA World Port Index · GOV.UK · GeoNames',
    ], await rootBundle.loadString('assets/licenses/Directory.txt'));
  });
}
