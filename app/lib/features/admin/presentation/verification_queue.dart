import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/admin_server.dart';
import 'admin_list.dart';

class VerificationQueue extends StatelessWidget {
  const VerificationQueue({super.key, required this.server});

  final AdminServer server;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return AdminList(
      server: server,
      title: labels.adminVerifications,
      operation: 'verifications',
      row: (row, act) {
        final verified = row['state'] == 'verified';
        Widget decide(String decision, String label) => TextButton(
          onPressed: () =>
              act('decide', {'id': row['id'], 'decision': decision}),
          child: Text(label),
        );
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('${row['name']}'),
          // The server refuses a review of one's own identity.
          subtitle: row['own'] == true
              ? Text(labels.adminOwnRequest)
              : Wrap(
                  children: verified
                      ? [decide('revoked', labels.adminRevoke)]
                      : [
                          decide('verified', labels.adminApprove),
                          decide('rejected', labels.adminReject),
                        ],
                ),
        );
      },
    );
  }
}
