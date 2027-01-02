import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'live_builder.dart';
import 'status_panel.dart';

/// Shown while an online value has not arrived or could not be fetched.
class DataMissing extends StatelessWidget {
  const DataMissing({
    super.key,
    required this.title,
    required this.state,
    required this.onRetry,
  });

  final String title;
  final LiveState<Object?> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return StatusPanel(
      icon: Icon(state.failed ? Icons.cloud_off : Icons.hourglass_empty),
      title: title,
      message: state.failed ? labels.dataFailed : labels.dataLoading,
      liveRegion: true,
      action: state.failed
          ? TextButton(onPressed: onRetry, child: Text(labels.tryAgain))
          : null,
    );
  }
}
