import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/section_card.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/admin_server.dart';
import '../data/second_factor.dart';
import 'audit_list.dart';
import 'reports_queue.dart';
import 'restrictions_list.dart';
import 'role_manager.dart';
import 'second_factor_form.dart';
import 'verification_queue.dart';

/// Each section appears only for the role the server reported.
class AdminScreen extends StatefulWidget {
  const AdminScreen({
    super.key,
    required this.roles,
    this.server = const AdminServer(),
    this.factor = const SecondFactor(),
  });

  final List<String> roles;
  final AdminServer server;
  final SecondFactor factor;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // A restored account must still prove the second factor on console entry.
  bool _unlocked = false;
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sections = <(IconData, String, Widget)>[
      if (widget.roles.contains('moderator')) ...[
        (
          Icons.flag_outlined,
          l.adminReports,
          ReportsQueue(server: widget.server),
        ),
        (
          Icons.block,
          l.adminRestricted,
          RestrictionsList(server: widget.server),
        ),
      ],
      if (widget.roles.contains('verifier'))
        (
          Icons.verified_user_outlined,
          l.adminVerifications,
          VerificationQueue(server: widget.server),
        ),
      if (widget.roles.contains('owner')) ...[
        (
          Icons.manage_accounts_outlined,
          l.adminRoles,
          RoleManager(server: widget.server),
        ),
        (Icons.history, l.adminAudit, AuditList(server: widget.server)),
      ],
    ];
    return Scaffold(
      body: ReadingBody(
        title: AppLocalizations.of(context).adminTitle,
        actions: const [SosButton()],
        child: !_unlocked
            ? SectionCard(
                children: [
                  const Icon(Icons.lock_outline, size: 32),
                  SecondFactorForm(
                    factor: widget.factor,
                    onPassed: () {
                      if (mounted && widget.factor.passed) {
                        setState(() => _unlocked = true);
                      }
                    },
                  ),
                ],
              )
            : sections.isEmpty
            ? Text(l.serverUnavailable)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final (index, section) in sections.indexed)
                        ChoiceChip(
                          avatar: Icon(section.$1, size: 18),
                          label: Text(section.$2),
                          selected: _section == index,
                          onSelected: (_) => setState(() => _section = index),
                        ),
                    ],
                  ),
                  SectionCard(children: [sections[_section].$3]),
                ],
              ),
      ),
    );
  }
}
