import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import 'local_help.dart';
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
        intro: const LocalHelp(),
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
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: ContactsSection(),
                ),
              ),
              const SizedBox(height: AppSpacing.screen),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: MedicalCardSection(),
                ),
              ),
              const EmergencyGuides(),
            ],
          ),
        ),
      ),
    );
  }
}
