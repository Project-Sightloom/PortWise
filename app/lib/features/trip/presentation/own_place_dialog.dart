import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';

typedef OwnPlaceDetails = ({String name, int visitMinutes});

class OwnPlaceDialog extends StatefulWidget {
  const OwnPlaceDialog({super.key});

  @override
  State<OwnPlaceDialog> createState() => _OwnPlaceDialogState();
}

class _OwnPlaceDialogState extends State<OwnPlaceDialog> {
  final _name = TextEditingController();
  int _minutes = 60;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final name = _name.text.trim();
    return AlertDialog(
      title: Text(labels.tripOwnPlace),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              maxLength: 60,
              decoration: InputDecoration(labelText: labels.tripOwnName),
              onChanged: (_) => setState(() {}),
            ),
            Text(labels.tripOwnVisit),
            Wrap(
              spacing: AppSpacing.small,
              children: [
                for (final minutes in const [15, 30, 60, 90, 120, 180])
                  ChoiceChip(
                    label: Text(labels.tripMinutes('$minutes')),
                    selected: _minutes == minutes,
                    onSelected: (_) => setState(() => _minutes = minutes),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: name.isEmpty
              ? null
              : () => Navigator.pop(context, (
                  name: name,
                  visitMinutes: _minutes,
                )),
          child: Text(labels.tripPickOnMap),
        ),
      ],
    );
  }
}
