import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';

class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labels = AppLocalizations.of(context);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: colors.error,
        foregroundColor: colors.onError,
      ),
      onPressed: () => Navigator.of(context).pushNamed<void>(AppRouter.emergency),
      child: Text(labels.sos, semanticsLabel: labels.sosLabel),
    );
  }
}
