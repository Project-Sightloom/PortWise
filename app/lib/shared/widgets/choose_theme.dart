import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/theme_controller.dart';
import '../../l10n/app_localizations.dart';

/// Saves a theme choice, reporting failure. Used by the menu and the cord.
Future<void> chooseTheme(
  BuildContext context,
  ThemeController controller,
  ThemeMode mode,
) async {
  if (mode == controller.mode) return;
  final reduced = AppMotion.reduced(context);
  final message = AppLocalizations.of(context).saveFailed;
  final saved = await controller.select(mode);
  if (!context.mounted) return;
  if (!saved) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  } else if (!reduced) {
    try {
      await HapticFeedback.selectionClick();
    } on PlatformException {
      // The choice was saved even if platform feedback is unavailable.
    } on MissingPluginException {
      // Haptics are optional on the web and unsupported platforms.
    }
  }
}
