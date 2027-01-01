import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/onboarding_state.dart';

class LanguageSelection extends StatelessWidget {
  const LanguageSelection({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return DropdownButtonFormField<String>(
      initialValue: value ?? '',
      isExpanded: true,
      itemHeight: null,
      decoration: InputDecoration(labelText: labels.language),
      items: [
        DropdownMenuItem(value: '', child: Text(labels.deviceDefault)),
        for (final code in OnboardingState.languages)
          DropdownMenuItem(
            value: code,
            child: Text(switch (code) {
              'hi' => 'हिन्दी',
              'ar' => 'العربية',
              _ => 'English',
            }),
          ),
      ],
      onChanged: (code) => onChanged(code == '' ? null : code),
    );
  }
}
