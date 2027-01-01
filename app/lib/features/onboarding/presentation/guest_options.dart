import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/onboarding_state.dart';
import '../onboarding_controller.dart';
import 'language_selection.dart';

class GuestOptions extends StatefulWidget {
  const GuestOptions({super.key, required this.flow, this.editing = false});

  final OnboardingController flow;
  final bool editing;

  @override
  State<GuestOptions> createState() => _GuestOptionsState();
}

class _GuestOptionsState extends State<GuestOptions> {
  late String? _language = widget.flow.language;
  late String? _currency = widget.flow.preferences.currency;
  late String? _role = widget.flow.preferences.role;

  Future<void> _save({bool openAccount = false}) async {
    if (widget.flow.saving) return;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    widget.flow.setLanguage(_language);
    await widget.flow.finish(currency: _currency, role: _role);
    if (openAccount && navigator.mounted && route?.isCurrent == true) {
      await navigator.pushNamed<void>(AppRouter.accountPage);
      return;
    }
    if (mounted && widget.editing) {
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.flow.sessionOnly ? l.sessionOnly : l.saved)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const gap = SizedBox(height: AppSpacing.section);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.preferences, style: Theme.of(context).textTheme.titleMedium),
        gap,
        LanguageSelection(
          value: _language,
          onChanged: (value) => _language = value,
        ),
        gap,
        DropdownButtonFormField<String>(
          initialValue: _currency ?? '',
          itemHeight: null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.currency),
          items: [
            DropdownMenuItem(value: '', child: Text(l.noChoice)),
            for (final code in OnboardingState.currencies)
              DropdownMenuItem(value: code, child: Text(code)),
          ],
          onChanged: (value) => _currency = value == '' ? null : value,
        ),
        gap,
        DropdownButtonFormField<String>(
          initialValue: _role ?? '',
          itemHeight: null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.role),
          items: [
            DropdownMenuItem(value: '', child: Text(l.noChoice)),
            for (final role in OnboardingState.roles)
              DropdownMenuItem(
                value: role,
                child: Text(role == 'seafarer' ? l.seafarer : l.visitor),
              ),
          ],
          onChanged: (value) => _role = value == '' ? null : value,
        ),
        gap,
        Text(l.roleNote, style: Theme.of(context).textTheme.bodySmall),
        gap,
        FilledButton(
          onPressed: widget.flow.saving ? null : () => _save(),
          child: Text(widget.editing ? l.save : l.guest),
        ),
        if (!widget.editing) ...[
          gap,
          OutlinedButton(
            onPressed: widget.flow.saving ? null : () => _save(openAccount: true),
            child: Text(l.accountEntry),
          ),
        ],
      ],
    );
  }
}
