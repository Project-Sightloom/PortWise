import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_scope.dart';
import '../../l10n/app_localizations.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    final labels = AppLocalizations.of(context);
    final reduced = AppMotion.reduced(context);
    final choices = {
      ThemeMode.system: labels.systemTheme,
      ThemeMode.light: labels.dayTheme,
      ThemeMode.dark: labels.nightTheme,
    };
    return PopupMenuButton<ThemeMode>(
      tooltip: labels.appearance,
      icon: const Icon(Icons.brightness_6_outlined),
      enabled: !controller.saving,
      initialValue: controller.mode,
      popUpAnimationStyle: reduced ? AnimationStyle.noAnimation : null,
      onSelected: (mode) async {
        if (mode == controller.mode) return;
        final saved = await controller.select(mode);
        if (!context.mounted) return;
        if (!saved) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(labels.saveFailed)),
          );
        } else if (!reduced) {
          try {
            await HapticFeedback.selectionClick();
          } on PlatformException {
            // The choice was saved even if platform feedback is unavailable.
          } on MissingPluginException {
            // Haptics are optional on the web and unsupported platforms.
          }
        }
      },
      itemBuilder: (context) => [
        for (final choice in choices.entries)
          PopupMenuItem(
            value: choice.key,
            height: AppSpacing.touchTarget,
            child: Semantics(
              selected: choice.key == controller.mode,
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 24,
                    child: choice.key == controller.mode
                        ? const Icon(Icons.check)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Text(
                      choice.value,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
