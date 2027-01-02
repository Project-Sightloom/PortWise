import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_component_themes.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final ThemeData day = _build(Brightness.light);
  static final ThemeData night = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark
        ? AppColors.nightBackground
        : AppColors.dayBackground;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: dark ? AppColors.nightPrimary : AppColors.dayPrimary,
          brightness: brightness,
        ).copyWith(
          primary: dark ? AppColors.nightPrimary : AppColors.dayPrimary,
          onPrimary: dark ? AppColors.nightBackground : AppColors.daySurface,
          secondary: dark ? AppColors.nightAccent : AppColors.dayAccent,
          onSecondary: AppColors.ink,
          tertiary: dark ? AppColors.nightSuccess : AppColors.daySuccess,
          surface: dark ? AppColors.nightSurface : AppColors.daySurface,
          onSurface: dark ? AppColors.nightText : AppColors.ink,
          onSurfaceVariant: dark
              ? AppColors.nightSecondary
              : AppColors.daySecondary,
          outlineVariant: dark ? AppColors.nightBorder : AppColors.dayBorder,
          error: dark ? AppColors.nightEmergency : AppColors.dayEmergency,
          onError: dark ? AppColors.nightBackground : AppColors.daySurface,
        );
    final base = ThemeData(colorScheme: scheme);
    final text = AppTypography.apply(base.textTheme);
    const target = Size.square(AppSpacing.touchTarget);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    );
    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: text,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      iconTheme: base.iconTheme.copyWith(color: scheme.primary, size: 24),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: scheme.secondary,
        checkmarkColor: scheme.onSecondary,
        labelStyle: text.labelLarge!.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge!.copyWith(
          color: scheme.onSecondary,
        ),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.12),
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: shape.copyWith(side: BorderSide(color: scheme.outlineVariant)),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: scheme.surface,
        shape: shape,
        textStyle: text.bodyLarge,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: target,
          foregroundColor: scheme.primary,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: target,
          shape: shape,
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screen,
            vertical: AppSpacing.small,
          ),
        ),
      ),
      inputDecorationTheme: AppComponentThemes.input(scheme),
      outlinedButtonTheme: AppComponentThemes.outlinedButton(
        scheme,
        text.labelLarge,
      ),
      dialogTheme: AppComponentThemes.dialog(scheme, text),
      snackBarTheme: AppComponentThemes.snackBar(scheme, text),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: target,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
    );
  }
}
