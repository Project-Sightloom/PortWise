import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../legal/presentation/developer_contact.dart';
import 'help_articles.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final found = [
      for (final article in helpArticles(labels))
        if (article.matches(_query)) article,
    ];
    return Scaffold(
      body: ReadingBody(
        title: labels.helpSupport,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: labels.helpSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.section),
            if (found.isEmpty) Text(labels.noResults),
            for (final article in found)
              ExpansionTile(
                key: ValueKey(article.title),
                title: Text(article.title),
                childrenPadding: const EdgeInsets.all(AppSpacing.screen),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Text(article.body)],
              ),
            const SizedBox(height: AppSpacing.section),
            const DeveloperContact(),
          ],
        ),
      ),
    );
  }
}
