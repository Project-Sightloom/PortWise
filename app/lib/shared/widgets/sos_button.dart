import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';

class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFC62127),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: () =>
          Navigator.of(context).pushNamed<void>(AppRouter.emergency),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.notifications_active_outlined),
          const SizedBox(width: 6),
          Text(labels.sos, semanticsLabel: labels.sosLabel),
        ],
      ),
    );
  }
}
