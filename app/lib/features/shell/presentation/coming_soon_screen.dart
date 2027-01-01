import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/status_panel.dart';

/// Honest placeholder for a section whose phase has not been built.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: title,
        actions: const [SosButton()],
        child: StatusPanel(
          icon: Icon(icon),
          title: labels.comingSoon,
          message: labels.comingSoonMessage,
        ),
      ),
    );
  }
}
