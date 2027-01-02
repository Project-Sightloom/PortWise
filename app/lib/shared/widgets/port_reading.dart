import 'package:material_ui/material_ui.dart';

import '../../core/net/website.dart';
import '../../l10n/app_localizations.dart';
import 'live_builder.dart';

/// A compact Home summary. Keep attribution and stale warnings beside
/// the value even when the phone is offline.
class PortReading extends StatelessWidget {
  const PortReading({
    super.key,
    required this.title,
    required this.state,
    required this.onRetry,
    this.onOpen,
    this.child,
  });
  final String title;
  final LiveState<Object?> state;
  final VoidCallback onRetry;
  final VoidCallback? onOpen;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = state.reading;
    final at = reading?.fetchedAt.toLocal();
    final site = reading == null ? null : secureWebsite(reading.link);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleSmall),
                  ),
                  if (onOpen != null) const Icon(Icons.chevron_right, size: 20),
                ],
              ),
              ?child,
              if (state.stale && at != null)
                Text(
                  l.dataOld(
                    '${MaterialLocalizations.of(context).formatShortDate(at)} ${TimeOfDay.fromDateTime(at).format(context)}',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              if (reading != null)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    textStyle: theme.textTheme.bodySmall,
                  ),
                  onPressed: site == null ? null : () => openWebsite(site),
                  child: Text(reading.source, textDirection: TextDirection.ltr),
                )
              else if (state.failed)
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.cloud_off_outlined),
                  label: Text(l.tryAgain),
                )
              else
                Text(l.dataLoading, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
