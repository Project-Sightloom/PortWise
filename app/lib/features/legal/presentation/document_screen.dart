import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../onboarding/domain/onboarding_state.dart';
import 'developer_contact.dart';

class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key, required this.privacy});

  final bool privacy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final version = privacy
        ? OnboardingState.noticeVersion
        : OnboardingState.termsVersion;
    final sections = privacy
        ? [
            (l.summary, l.privacyShort),
            (l.stored, l.storedText),
            (l.account, l.accountPrivacy),
            (l.postsTitle, l.postsText),
            (l.mapTitle, l.mapPrivacy),
            (l.liveTitle, l.liveText),
            (l.arTitle, l.arPrivacy),
            (l.sosDataTitle, l.sosDataText),
            (l.trTitle, l.trPrivacy),
            (l.control, l.controlText),
            (l.support, l.supportText),
          ]
        : [
            (l.eligibility, l.eligibilityText),
            (l.account, l.accountTerms),
            (l.safety, l.safetyText),
            (l.postsTitle, l.postsText),
            (l.licence, l.licenceText),
            (l.changes, l.changesText),
          ];
    return Scaffold(
      body: ReadingBody(
        title: privacy ? l.privacy : l.terms,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('v$version · 2027-01-01', textDirection: TextDirection.ltr),
            Text(l.firstEdition, style: text.bodySmall),
            for (final item in sections) ...[
              const SizedBox(height: AppSpacing.screen),
              Semantics(header: true, child: Text(item.$1, style: text.titleMedium)),
              const SizedBox(height: AppSpacing.small),
              SelectableText(item.$2, style: text.bodyLarge),
            ],
            const SizedBox(height: AppSpacing.screen),
            const DeveloperContact(),
          ],
        ),
      ),
    );
  }
}
