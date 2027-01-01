import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final ThemeData day = _build(Brightness.light);
  static final ThemeData night = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark ? AppColors.nightBackground : AppColors.dayBackground;
    final scheme = ColorScheme.fromSeed(
      seedColor: dark ? AppColors.nightPrimary : AppColors.dayPrimary,
      brightness: brightness,
    ).copyWith(
      primary: dark ? AppColors.nightPrimary : AppColors.dayPrimary,
      onPrimary: dark ? AppColors.nightBackground : AppColors.daySurface,
      secondary: dark ? AppColors.nightAccent : AppColors.dayAccent,
      onSecondary: AppColors.ink,
      surface: dark ? AppColors.nightSurface : AppColors.daySurface,
      onSurface: dark ? AppColors.nightText : AppColors.ink,
      onSurfaceVariant: dark ? AppColors.nightSecondary : AppColors.daySecondary,
      outlineVariant: dark ? AppColors.nightBorder : AppColors.dayBorder,
      error: dark ? AppColors.nightEmergency : AppColors.dayEmergency,
      onError: dark ? AppColors.nightBackground : AppColors.daySurface,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    );
    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: AppTypography.apply(base.textTheme),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        titleTextStyle: AppTypography.apply(base.textTheme).titleLarge?.copyWith(color: scheme.onSurface),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          shape: shape,
        ),
      ),
    );
  }
}
