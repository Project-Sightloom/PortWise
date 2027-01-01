import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Status is conveyed by a heading and an icon, never by colour alone.
class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.details,
    this.action,
    this.liveRegion = false,
  });

  final Widget icon;
  final String title;
  final String? message;
  final Widget? details;
  final Widget? action;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.section);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              liveRegion: liveRegion,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(child: icon),
                  gap,
                  Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  if (message != null) ...[
                    gap,
                    Text(
                      message!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (details != null) ...[gap, details!],
            if (action != null) ...[gap, action!],
          ],
        ),
      ),
    );
  }
}
