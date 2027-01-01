import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'app_typography.dart';

void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final family in const [
      AppTypography.heading,
      AppTypography.body,
      AppTypography.numbers,
    ]) {
      final file = family.replaceAll(' ', '');
      final license = await rootBundle.loadString('assets/licenses/$file.txt');
      yield LicenseEntryWithLineBreaks([family], license);
    }
  });
}
