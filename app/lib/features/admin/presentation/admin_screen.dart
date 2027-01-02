import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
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
  late bool _unlocked = widget.factor.passed;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.screen);
    return Scaffold(
      body: ReadingBody(
        title: AppLocalizations.of(context).adminTitle,
        actions: const [SosButton()],
        child: !_unlocked
            ? SecondFactorForm(
                factor: widget.factor,
                onPassed: () => setState(() => _unlocked = true),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.roles.contains('moderator')) ...[
                    ReportsQueue(server: widget.server),
                    gap,
                    RestrictionsList(server: widget.server),
                    gap,
                  ],
                  if (widget.roles.contains('verifier')) ...[
                    VerificationQueue(server: widget.server),
                    gap,
                  ],
                  if (widget.roles.contains('owner')) ...[
                    RoleManager(server: widget.server),
                    gap,
                    AuditList(server: widget.server),
                  ],
                ],
              ),
      ),
    );
  }
}
