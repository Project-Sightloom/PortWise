import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';

class MyTripBar extends StatelessWidget {
  const MyTripBar({
    super.key,
    required this.count,
    required this.onClear,
    this.onPlan,
  });

  final int count;
  final VoidCallback onClear;
  final VoidCallback? onPlan;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screen,
          vertical: AppSpacing.small,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  labels.myTrip(count),
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ),
            TextButton(onPressed: onClear, child: Text(labels.clearTrip)),
            if (onPlan != null)
              FilledButton(onPressed: onPlan, child: Text(labels.tripPlan)),
          ],
        ),
      ),
    );
  }
}
