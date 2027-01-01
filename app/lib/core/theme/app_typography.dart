import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const heading = 'Manrope';
  static const body = 'Inter';
  static const numbers = 'IBM Plex Mono';

  static TextTheme apply(TextTheme base) {
    final text = base.apply(fontFamily: body);
    TextStyle? title(TextStyle? style, double size) => style?.copyWith(
      fontFamily: heading,
      fontFamilyFallback: const [body],
      fontSize: size,
      fontWeight: size == 24 ? FontWeight.w700 : FontWeight.w600,
      letterSpacing: 0,
    );

    return text.copyWith(
      headlineSmall: title(text.headlineSmall, 24),
      titleLarge: title(text.titleLarge, 22),
      titleMedium: title(text.titleMedium, 18),
      titleSmall: title(text.titleSmall, 16),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 15),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 15),
      bodySmall: text.bodySmall?.copyWith(fontSize: 13),
      labelLarge: title(text.labelLarge, 15),
      labelSmall: text.labelSmall?.copyWith(fontSize: 12),
    );
  }

  static TextStyle? numeric(TextTheme text) => text.bodySmall?.copyWith(
    fontFamily: numbers,
    fontFamilyFallback: const [body],
    fontWeight: FontWeight.w400,
  );
}
