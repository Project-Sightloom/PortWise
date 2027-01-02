import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Shown when something kept on the device could not be read.
class StoredFailure extends StatelessWidget {
  const StoredFailure({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labels.storedFailed),
        TextButton(onPressed: onRetry, child: Text(labels.retry)),
      ],
    );
  }
}
