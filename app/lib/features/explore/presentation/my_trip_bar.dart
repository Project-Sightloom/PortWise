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
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: labels.clearTrip,
                  onPressed: onClear,
                  icon: const Icon(Icons.clear_all),
                ),
                Flexible(
                  child: Text(
                    labels.myTrip(count),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            if (onPlan != null)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.onSecondary,
                ),
                onPressed: onPlan,
                child: Text(labels.tripPlan),
              ),
          ],
        ),
      ),
    );
  }
}
