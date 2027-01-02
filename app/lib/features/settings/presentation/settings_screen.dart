import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/section_card.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../account/account_controller.dart';
import '../../account/presentation/account_entry.dart';
import '../../account/presentation/delete_account_tile.dart';
import '../../admin/presentation/admin_entry.dart';
import '../../legal/presentation/developer_contact.dart';
import '../../onboarding/onboarding_controller.dart';
import '../../onboarding/presentation/guest_options.dart';
import 'delete_data_tile.dart';
import '../../../shared/widgets/theme_selector.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.flow, this.account});

  final OnboardingController flow;
  final AccountController? account;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _query = '';

  Future<void> _reset() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.resetGuest),
        content: Text(l.resetExplanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(MaterialLocalizations.of(dialog).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l.resetGuest),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final account = widget.account;
    if (account != null && (account.busy || account.signedIn)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.signOutFirst)));
      return;
    }
    final cleared = await widget.flow.clearGuest();
    if (!mounted) return;
    if (cleared) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.resetFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final rows = [
      (l.privacy, AppRouter.privacy, 'privacy'),
      (l.terms, AppRouter.terms, 'terms'),
      (l.licences, AppRouter.licences, 'licenses licences'),
    ].where((row) => '${row.$1} ${row.$3}'.toLowerCase().contains(_query));
    final showArrival =
        'splash'.contains(_query) || l.arrival.toLowerCase().contains(_query);
    return Scaffold(
      body: ReadingBody(
        title: l.settings,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.account case final account?)
              SectionCard(
                children: [
                  AccountEntry(account: account),
                  AdminEntry(account: account),
                ],
              ),
            SectionCard(
              children: [
                Row(
                  children: [
                    const Icon(Icons.palette_outlined),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(l.appearance, style: text.titleMedium),
                    ),
                    const ThemeSelector(),
                  ],
                ),
                ListenableBuilder(
                  listenable: widget.flow,
                  builder: (context, _) =>
                      GuestOptions(flow: widget.flow, editing: true),
                ),
              ],
            ),
            SectionCard(
              title: l.about,
              icon: Icons.info_outline,
              children: [const DeveloperContact()],
            ),
            SectionCard(
              children: [
                Text(l.legal, style: text.titleMedium),
                TextField(
                  decoration: InputDecoration(
                    labelText: l.search,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
                if (rows.isEmpty && !showArrival) Text(l.noResults),
                for (final row in rows)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(row.$1),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, row.$2),
                  ),
                if (showArrival)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.play_circle_outline),
                    title: Text(l.arrival),
                    onTap: () =>
                        Navigator.pushNamed(context, AppRouter.arrival),
                  ),
              ],
            ),
            SectionCard(
              children: [
                TextButton(onPressed: _reset, child: Text(l.resetGuest)),
                DeleteDataTile(flow: widget.flow, account: widget.account),
                if (widget.account case final account?)
                  DeleteAccountTile(account: account),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
