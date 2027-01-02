import 'package:material_ui/material_ui.dart';

import '../../../core/server/server_call.dart';
import '../../../core/server/server_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../account_controller.dart';

/// Permanently removes the account and everything posted with it.
class DeleteAccountTile extends StatelessWidget {
  const DeleteAccountTile({super.key, required this.account});

  final AccountController account;

  Future<void> _delete(BuildContext context) async {
    final labels = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(labels.deleteAccountWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(MaterialLocalizations.of(dialog).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(labels.deleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await serverCall('portwise_delete_account');
      await account.signOut();
    } catch (issue) {
      messenger.showSnackBar(
        SnackBar(content: Text(serverIssueLabel(labels, issue))),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: account,
    builder: (context, _) => !account.signedIn || account.sample
        ? const SizedBox.shrink()
        : TextButton(
            onPressed: () => _delete(context),
            child: Text(AppLocalizations.of(context).deleteAccount),
          ),
  );
}
