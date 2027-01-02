import 'package:material_ui/material_ui.dart';

import '../../core/data/reading.dart';
import '../../core/net/website.dart';
import '../../l10n/app_localizations.dart';

/// Where a value came from and when, with the link its licence asks for.
class DataCredit extends StatelessWidget {
  const DataCredit({
    super.key,
    required this.reading,
    required this.stale,
    required this.busy,
    required this.onRefresh,
  });

  final Reading<Object?> reading;
  final bool stale;
  final bool busy;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final format = MaterialLocalizations.of(context);
    final at = reading.fetchedAt.toLocal();
    final when =
        '${format.formatShortDate(at)} '
        '${TimeOfDay.fromDateTime(at).format(context)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                stale ? labels.dataOld(when) : labels.dataUpdated(when),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: stale
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: labels.refreshData,
              icon: const Icon(Icons.sync),
              onPressed: busy ? null : onRefresh,
            ),
          ],
        ),
        TextButton(
          onPressed: switch (secureWebsite(reading.link)) {
            final link? => () => openWebsite(link),
            null => null,
          },
          child: Text(reading.source, textDirection: TextDirection.ltr),
        ),
      ],
    );
  }
}
