import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Group related controls without imposing any fixed height on translated text.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.children, this.title, this.icon});
  final List<Widget> children;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.section,
        children: [
          if (title case final label?)
            Semantics(
              header: true,
              child: Row(
                children: [
                  if (icon case final glyph?) ...[
                    Icon(glyph),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ...children,
        ],
      ),
    ),
  );
}
