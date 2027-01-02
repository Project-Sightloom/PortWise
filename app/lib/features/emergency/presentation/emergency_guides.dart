import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Short offline steps. No phone numbers: none have been verified.
class EmergencyGuides extends StatelessWidget {
  const EmergencyGuides({super.key});

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Column(
      children: [
        for (final (title, steps) in [
          (labels.guidePassport, labels.guidePassportSteps),
          (labels.guideMissed, labels.guideMissedSteps),
          (labels.guideMind, labels.guideMindSteps),
        ])
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            title: Text(title),
            children: [Text(steps)],
          ),
      ],
    );
  }
}
