import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'clock_text.dart';

/// Reads the saved port details again. Weather and currency show their own
/// time and refresh button.
class SyncStatus extends StatelessWidget {
  const SyncStatus({
    super.key,
    required this.checkedAt,
    required this.onRefresh,
  });

  final DateTime checkedAt;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            labels.checkedAt(clockText(checkedAt.toLocal())),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        IconButton(
          tooltip: labels.refreshData,
          icon: const Icon(Icons.sync),
          onPressed: onRefresh,
        ),
      ],
    );
  }
}
