import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/admin_server.dart';
import 'admin_list.dart';

/// Owner only. The latest admin actions, as the server recorded them.
class AuditList extends StatelessWidget {
  const AuditList({super.key, required this.server});

  final AdminServer server;

  @override
  Widget build(BuildContext context) => AdminList(
    server: server,
    title: AppLocalizations.of(context).adminAudit,
    operation: 'audit',
    row: (row, act) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${row['action']} · ${row['actor']}'),
      subtitle: Text('${row['at']}\n${row['target']}'),
    ),
  );
}
