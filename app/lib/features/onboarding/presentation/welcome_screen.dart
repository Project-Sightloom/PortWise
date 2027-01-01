import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../onboarding_controller.dart';
import 'guest_options.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.flow});

  final OnboardingController flow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: l.welcome,
        actions: const [SosButton()],
        intro: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              child: Image.asset('assets/branding/portwise.png', width: 88),
            ),
            const SizedBox(height: AppSpacing.section),
            Text(l.guestInfo),
            TextButton(
              onPressed: flow.saving
                  ? null
                  : () => flow.finish(
                      currency: flow.preferences.currency,
                      role: flow.preferences.role,
                    ),
              child: Text(l.skip),
            ),
          ],
        ),
        child: GuestOptions(flow: flow),
      ),
    );
  }
}
