import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../account_controller.dart';
import '../domain/member_profile.dart';
import 'profile_editor.dart';
import 'verification_panel.dart';

class ProfilePanel extends StatefulWidget {
  const ProfilePanel({super.key, required this.account, required this.profile});

  final AccountController account;
  final MemberProfile profile;

  @override
  State<ProfilePanel> createState() => _ProfilePanelState();
}

class _ProfilePanelState extends State<ProfilePanel> {
  bool _editing = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile = widget.profile;
    final account = widget.account;
    if (_editing || !profile.complete) {
      return ProfileEditor(
        account: account,
        profile: profile,
        close: () => setState(() => _editing = false),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
        Text(profile.seafarer ? l.seafarer : l.visitor),
        if (profile.rank != null) Text(rankLabel(l, profile.rank!)),
        TextButton(
          onPressed: account.busy ? null : () => setState(() => _editing = true),
          child: Text(l.editProfile),
        ),
        const SizedBox(height: AppSpacing.section),
        VerificationPanel(account: account, profile: profile),
      ],
    );
  }
}
