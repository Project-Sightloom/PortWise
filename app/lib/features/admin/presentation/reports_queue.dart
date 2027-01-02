import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../data/admin_server.dart';
import 'admin_list.dart';

class ReportsQueue extends StatelessWidget {
  const ReportsQueue({super.key, required this.server});

  final AdminServer server;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return AdminList(
      server: server,
      title: labels.adminReports,
      operation: 'reports',
      row: (row, act) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${row['title']}'),
              Text('${row['body']}'),
              Text('${row['author']}'),
              for (final reason in row['reasons'] as List<Object?>? ?? const [])
                Text('• $reason'),
              Wrap(
                children: [
                  TextButton(
                    onPressed: () => act('hide', {'id': row['id']}),
                    child: Text(labels.adminHide),
                  ),
                  TextButton(
                    onPressed: () => act('dismiss', {'id': row['id']}),
                    child: Text(labels.adminDismiss),
                  ),
                  TextButton(
                    onPressed: () => act('restrict', {'id': row['id']}),
                    child: Text(labels.adminRestrict),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
