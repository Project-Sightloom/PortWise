import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/admin_server.dart';
import 'admin_list.dart';

/// Members who cannot post for now, and the way to lift it early.
class RestrictionsList extends StatelessWidget {
  const RestrictionsList({super.key, required this.server});

  final AdminServer server;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return AdminList(
      server: server,
      title: labels.adminRestricted,
      operation: 'restrictions',
      row: (row, act) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('${row['name']}'),
        subtitle: Text(
          MaterialLocalizations.of(context)
              .formatMediumDate(DateTime.parse('${row['until']}').toLocal()),
        ),
        trailing: TextButton(
          onPressed: () => act('unrestrict', {'id': row['id']}),
          child: Text(labels.adminLift),
        ),
      ),
    );
  }
}
