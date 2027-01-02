import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/admin_server.dart';
import 'admin_list.dart';

/// Owner only. Grants a role by exact email, and revokes it.
class RoleManager extends StatefulWidget {
  const RoleManager({super.key, required this.server});

  final AdminServer server;

  @override
  State<RoleManager> createState() => _RoleManagerState();
}

class _RoleManagerState extends State<RoleManager> {
  final _email = TextEditingController();
  String _role = 'moderator';
  int? _days = 30;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final roles = {
      'moderator': labels.roleModerator,
      'verifier': labels.roleVerifier,
    };
    return AdminList(
      server: widget.server,
      title: labels.adminRoles,
      operation: 'roles',
      header: (act) => Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: labels.adminEmail),
          ),
          DropdownButtonFormField<String>(
            isExpanded: true,
            itemHeight: null,
            initialValue: _role,
            items: [
              for (final MapEntry(:key, :value) in roles.entries)
                DropdownMenuItem(value: key, child: Text(value)),
            ],
            onChanged: (value) => _role = value ?? _role,
          ),
          DropdownButtonFormField<int?>(
            isExpanded: true,
            itemHeight: null,
            initialValue: _days,
            items: [
              for (final days in const [7, 30, 90])
                DropdownMenuItem(
                  value: days,
                  child: Text(labels.adminDays('$days')),
                ),
              DropdownMenuItem(child: Text(labels.adminUntilRevoked)),
            ],
            onChanged: (value) => _days = value,
          ),
          FilledButton(
            onPressed: () => act('grant', {
              'email': _email.text.trim(),
              'role': _role,
              'days': _days,
            }),
            child: Text(labels.adminGrant),
          ),
        ],
      ),
      row: (row, act) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('${row['email']}'),
        subtitle: Text(roles[row['role']] ?? '${row['role']}'),
        trailing: TextButton(
          onPressed: () =>
              act('revoke', {'id': row['id'], 'role': row['role']}),
          child: Text(labels.adminRevoke),
        ),
      ),
    );
  }
}
