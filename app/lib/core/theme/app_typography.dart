import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static TextTheme apply(TextTheme base) => base.copyWith(
    headlineSmall: base.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
    titleLarge: base.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w600),
    titleMedium: base.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
    titleSmall: base.titleSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 15),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 15),
    bodySmall: base.bodySmall?.copyWith(fontSize: 13),
    labelLarge: base.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    labelSmall: base.labelSmall?.copyWith(fontSize: 12),
  );
}
