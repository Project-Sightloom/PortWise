import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/status_panel.dart';
import '../account_controller.dart';
import '../domain/member_profile.dart';

class VerificationPanel extends StatelessWidget {
  const VerificationPanel({super.key, required this.account, required this.profile});

  final AccountController account;
  final MemberProfile profile;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (!profile.seafarer) return Text(l.visitorHint);
    final pending = profile.review == Review.pending;
    final title = switch (profile.review) {
      Review.none => l.unverified,
      Review.pending => l.reviewPending,
      Review.verified => l.verifiedSailor,
      Review.rejected => l.reviewDeclined,
      Review.revoked => l.reviewRevoked,
    };
    final description = switch (profile.review) {
      Review.none => l.reviewInfo,
      Review.pending => l.pendingInfo,
      Review.verified when profile.canPostAnonymously => l.verifiedInfo,
      _ => l.reviewSupport,
    };
    return StatusPanel(
      liveRegion: true,
      icon: Icon(
        profile.verified ? Icons.verified_outlined : Icons.badge_outlined,
      ),
      title: title,
      message: description,
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pending || profile.review == Review.none)
            FilledButton(
              onPressed: account.busy
                  ? null
                  : () => account.verification(withdraw: pending),
              child: Text(pending ? l.withdraw : l.requestReview),
            ),
          if (!account.sample) ...[
            const SizedBox(height: AppSpacing.small),
            TextButton(
              onPressed: account.busy ? null : account.refresh,
              child: Text(l.refreshAccount),
            ),
          ],
        ],
      ),
    );
  }
}
