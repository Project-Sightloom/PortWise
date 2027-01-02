import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/account_controller.dart';
import '../data/admin_server.dart';

/// The Settings row for staff. It stays empty unless the server names a role.
class AdminEntry extends StatefulWidget {
  const AdminEntry({
    super.key,
    required this.account,
    this.server = const AdminServer(),
  });

  final AccountController account;
  final AdminServer server;

  @override
  State<AdminEntry> createState() => _AdminEntryState();
}

class _AdminEntryState extends State<AdminEntry> {
  List<String> _roles = const [];
  String? _checked;

  @override
  void initState() {
    super.initState();
    widget.account.addListener(_check);
    _check();
  }

  @override
  void dispose() {
    widget.account.removeListener(_check);
    super.dispose();
  }

  Future<void> _check() async {
    final id = widget.account.profile?.id;
    if (id == _checked) return;
    _checked = id;
    setState(() => _roles = const []);
    if (id == null || widget.account.sample) return;
    try {
      final roles = await widget.server.roles();
      if (mounted && _checked == id) setState(() => _roles = roles);
    } catch (_) {
      // No role shown when the server cannot confirm one.
    }
  }

  @override
  Widget build(BuildContext context) => _roles.isEmpty
      ? const SizedBox.shrink()
      : ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.admin_panel_settings_outlined),
          title: Text(AppLocalizations.of(context).adminTitle),
          onTap: () =>
              Navigator.pushNamed(context, AppRouter.admin, arguments: _roles),
        );
}
