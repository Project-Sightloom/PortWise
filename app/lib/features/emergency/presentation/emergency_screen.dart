import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/status_panel.dart';
import 'contacts_section.dart';
import 'emergency_guides.dart';
import 'location_section.dart';
import 'medical_card_section.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: ReadingBody(
        title: labels.helpTitle,
        intro: StatusPanel(
          icon: Icon(
            Icons.phone_disabled_outlined,
            color: theme.colorScheme.error,
          ),
          title: labels.noContacts,
          message: labels.noCalls,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in [
                (labels.aboard, labels.crew),
                (labels.ashore, labels.localHelp),
              ]) ...[
                Semantics(
                  header: true,
                  child: Text(item.$1, style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: AppSpacing.small),
                Text(item.$2, style: theme.textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.screen),
              ],
              const LocationSection(),
              const SizedBox(height: AppSpacing.screen),
              const ContactsSection(),
              const SizedBox(height: AppSpacing.screen),
              const MedicalCardSection(),
              const EmergencyGuides(),
            ],
          ),
        ),
      ),
    );
  }
}
