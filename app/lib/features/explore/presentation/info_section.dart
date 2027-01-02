import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

/// A heading with its lines of selectable text.
class InfoSection extends StatelessWidget {
  const InfoSection({super.key, required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: AppSpacing.small),
          for (final line in lines)
            SelectableText(line, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
