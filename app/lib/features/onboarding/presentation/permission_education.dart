import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../onboarding_controller.dart';

class PermissionEducation extends StatelessWidget {
  const PermissionEducation({super.key, required this.flow});

  final OnboardingController flow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: l.permissions,
        actions: const [SosButton()],
        intro: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.optionalAccess, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.section),
            FilledButton(onPressed: flow.welcome, child: Text(l.nextStep)),
          ],
        ),
        child: Column(
          children: [
            for (final item in [
              (Icons.location_on_outlined, l.locationUse),
              (Icons.camera_alt_outlined, l.photoUse),
              (Icons.mic_none, l.voiceUse),
              (Icons.contacts_outlined, l.contactUse),
              (Icons.notifications_outlined, l.alertUse),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(item.$1),
                title: Text(item.$2),
              ),
          ],
        ),
      ),
    );
  }
}
