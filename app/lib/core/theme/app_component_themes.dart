import 'package:material_ui/material_ui.dart';

import 'app_spacing.dart';

/// Styles for form controls, dialogs and messages.
///
/// Control edges use the secondary text colour: the approved border colour is
/// for cards and is too faint to identify an input or a button.
abstract final class AppComponentThemes {
  static final BorderRadius _corners = BorderRadius.circular(AppSpacing.radius);

  static InputDecorationThemeData input(ColorScheme colors) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: _corners,
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecorationThemeData(
      border: border(colors.onSurfaceVariant),
      enabledBorder: border(colors.onSurfaceVariant),
      focusedBorder: border(colors.primary, 2),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error, 2),
      disabledBorder: border(colors.outlineVariant),
    );
  }

  static OutlinedButtonThemeData outlinedButton(
    ColorScheme colors,
    TextStyle? label,
  ) => OutlinedButtonThemeData(
    style:
        OutlinedButton.styleFrom(
          minimumSize: const Size.square(AppSpacing.touchTarget),
          shape: RoundedRectangleBorder(borderRadius: _corners),
          textStyle: label,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screen,
            vertical: AppSpacing.small,
          ),
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? colors.outlineVariant
                  : states.contains(WidgetState.focused)
                  ? colors.primary
                  : colors.onSurfaceVariant,
              width: states.contains(WidgetState.focused) ? 2 : 1,
            ),
          ),
        ),
  );

  static DialogThemeData dialog(ColorScheme colors, TextTheme text) =>
      DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: _corners,
          side: BorderSide(color: colors.outlineVariant),
        ),
        // Styles given here skip the app's localised line height, so it is set.
        // The content keeps the default style, which already has it.
        titleTextStyle: text.titleMedium?.copyWith(
          color: colors.onSurface,
          height: 1.5,
        ),
      );

  static SnackBarThemeData snackBar(ColorScheme colors, TextTheme text) =>
      SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.onSurface,
        contentTextStyle: text.bodyLarge?.copyWith(
          color: colors.surface,
          height: 1.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: _corners),
      );
}
