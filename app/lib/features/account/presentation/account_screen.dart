import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../account_controller.dart';
import '../data/account_repository.dart';
import 'email_form.dart';
import 'profile_panel.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.account});

  final AccountController account;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () {
      final account = widget.account;
      if (account.signedIn && !account.sample && !account.busy) {
        account.refresh();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final account = widget.account;
      if (account.signedIn && !account.busy) {
        account.refresh();
      } else {
        account.connect();
      }
    });
  }

  String? _feedback(AppLocalizations l) {
    final account = widget.account;
    return switch (account.issue) {
      AccountIssue.denied => l.accountDenied,
      AccountIssue.incorrect => l.invalidCredentials,
      AccountIssue.retryLater => l.tooMany,
      AccountIssue.unconfirmed => l.confirmEmail,
      AccountIssue.unavailable => l.accountError,
      null => switch (account.notice) {
        AccountNotice.codeSent => l.checkEmail,
        AccountNotice.passwordChanged => l.passwordChanged,
        AccountNotice.saved => l.savedProfile,
        AccountNotice.browser => l.browserHint,
        null => null,
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: AppSpacing.section);
    return Scaffold(
      body: ListenableBuilder(
        listenable: account,
        builder: (context, child) {
          final profile = account.profile;
          final feedback = _feedback(l);
          return ReadingBody(
            title: l.account,
            actions: const [SosButton()],
            intro: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(account.sample ? Icons.science_outlined : Icons.person_outline),
                gap,
                Text(
                  account.sample
                      ? l.sample
                      : (account.signedIn ? l.myProfile : l.freeAccount),
                  style: text.titleMedium,
                ),
                gap,
                Text(account.sample ? l.sampleInfo : l.accountInfo),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRouter.privacy),
                  child: Text(l.privacy),
                ),
                if (account.signedIn)
                  TextButton(
                    onPressed: account.busy ? null : account.signOut,
                    child: Text(l.signOut),
                  ),
                if (account.busy)
                  Semantics(liveRegion: true, child: Text(l.working)),
                if (feedback != null)
                  Semantics(liveRegion: true, child: Text(feedback)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (profile != null)
                  ProfilePanel(
                    key: ValueKey(profile.id),
                    account: account,
                    profile: profile,
                  )
                else if (account.signedIn)
                  FilledButton(
                    onPressed: account.busy ? null : account.refresh,
                    child: Text(l.refreshAccount),
                  )
                else if (account.connected)
                  EmailForm(account: account)
                else if (account.configured)
                  FilledButton(
                    onPressed: account.busy ? null : account.connect,
                    child: Text(l.retryAccount),
                  )
                else ...[
                  Text(l.notConfigured),
                  if (account.canSample) ...[
                    gap,
                    Text(l.sampleInfo),
                    gap,
                    FilledButton(
                      onPressed: account.startSample,
                      child: Text(l.sampleLogin),
                    ),
                  ],
                ],
                gap,
                TextButton(
                  onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                  child: Text(account.signedIn ? l.backHome : l.guest),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
