import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../account_controller.dart';

class AccountEntry extends StatelessWidget {
  const AccountEntry({
    super.key,
    required this.account,
    this.onlyIncomplete = false,
  });

  final AccountController account;
  final bool onlyIncomplete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: account,
      builder: (context, child) {
        if (onlyIncomplete &&
            (!account.signedIn ||
                account.busy ||
                account.profile?.complete == true)) {
          return const SizedBox.shrink();
        }
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(account.signedIn ? l.myProfile : l.accountEntry),
          subtitle: Text(
            account.sample
                ? l.sample
                : account.profile?.name.trim().isNotEmpty == true
                ? account.profile!.name
                : l.account,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, AppRouter.accountPage),
        );
      },
    );
  }
}
