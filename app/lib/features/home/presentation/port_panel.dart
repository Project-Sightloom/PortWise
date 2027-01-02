import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/data/local_read_result.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/status_panel.dart';
import '../domain/port_summary.dart';

class PortPanel extends StatelessWidget {
  const PortPanel({
    super.key,
    required this.result,
    required this.onRetry,
    this.onSample,
    this.onChoose,
  });

  final LocalReadResult<PortSummary>? result;
  final VoidCallback onRetry;

  /// Offered only while no port is loaded. Null in release builds.
  final VoidCallback? onSample;

  /// Opens the port list. Null while the saved choice cannot be read.
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final data = result;
    if (data == null) {
      return StatusPanel(
        liveRegion: true,
        icon: AppMotion.reduced(context)
            ? const Icon(Icons.hourglass_empty)
            : const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
        title: labels.reading,
      );
    }
    if (data is LocalData<PortSummary> && data.value.sample) {
      return StatusPanel(
        liveRegion: true,
        icon: const Icon(Icons.science_outlined),
        title: data.value.name,
        message: labels.sampleNotice,
      );
    }
    if (data is LocalData<PortSummary>) {
      final utc = DateFormat(
        'yyyy-MM-dd HH:mm:ss',
        'en',
      ).format(data.verifiedAt.toUtc());
      return StatusPanel(
        liveRegion: true,
        icon: Icon(
          Icons.check_circle_outline,
          color: theme.colorScheme.tertiary,
        ),
        title: data.value.name,
        details: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(labels.source, style: theme.textTheme.titleSmall),
            Text(data.source),
            const SizedBox(height: AppSpacing.section),
            Text(labels.verified, style: theme.textTheme.titleSmall),
            Text(
              '$utc UTC',
              style: AppTypography.numeric(theme.textTheme),
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      );
    }
    final failed = data is LocalReadFailure<PortSummary>;
    return StatusPanel(
      liveRegion: true,
      icon: Icon(failed ? Icons.error_outline : Icons.folder_open_outlined),
      title: failed ? labels.readFailed : labels.unavailable,
      message: failed ? labels.retryHint : labels.emptyPort,
      action: Wrap(
        spacing: AppSpacing.small,
        runSpacing: AppSpacing.small,
        children: [
          if (onChoose != null) ...[
            FilledButton(
              onPressed: onChoose,
              child: Text(labels.portChoose, textAlign: TextAlign.center),
            ),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(labels.retry, textAlign: TextAlign.center),
            ),
          ] else
            FilledButton(
              onPressed: onRetry,
              child: Text(labels.retry, textAlign: TextAlign.center),
            ),
          if (!failed && onSample != null)
            TextButton(
              onPressed: onSample,
              child: Text(labels.samplePort, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}
