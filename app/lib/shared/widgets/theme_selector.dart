import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_scope.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    return PopupMenuButton<ThemeMode>(
      tooltip: 'Appearance',
      icon: const Icon(Icons.brightness_6_outlined),
      enabled: !controller.saving,
      initialValue: controller.mode,
      onSelected: (mode) async {
        final saved = await controller.select(mode);
        if (!saved && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appearance could not be saved.')),
          );
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: ThemeMode.system, child: Text('System Default')),
        PopupMenuItem(value: ThemeMode.light, child: Text('Harbour Day')),
        PopupMenuItem(value: ThemeMode.dark, child: Text('Ocean Night')),
      ],
    );
  }
}
