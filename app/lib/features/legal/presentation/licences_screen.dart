import 'package:flutter/foundation.dart' show LicenseEntry, LicenseRegistry;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';

class LicencesScreen extends StatefulWidget {
  const LicencesScreen({super.key});

  @override
  State<LicencesScreen> createState() => _LicencesScreenState();
}

class _LicencesScreenState extends State<LicencesScreen> {
  final _entries = LicenseRegistry.licenses.toList();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: l.licences,
        actions: const [SosButton()],
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: l.search,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
            ),
            FutureBuilder<List<LicenseEntry>>(
              future: _entries,
              builder: (context, snapshot) {
                if (snapshot.hasError) return Text(l.unreadable);
                if (!snapshot.hasData) return Text(l.loading);
                final entries = snapshot.requireData.where(
                  (entry) => entry.packages.join(' ').toLowerCase().contains(_query),
                );
                if (entries.isEmpty) return Text(l.noResults);
                return Column(
                  children: [
                    for (final entry in entries)
                      ExpansionTile(
                        key: ObjectKey(entry),
                        title: Text(entry.packages.join(', ')),
                        children: [
                          Builder(
                            builder: (context) => SelectableText(
                              entry.paragraphs.map((p) => p.text).join('\n\n'),
                              textDirection: TextDirection.ltr,
                            ),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
