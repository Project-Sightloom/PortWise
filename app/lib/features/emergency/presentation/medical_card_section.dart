import 'package:material_ui/material_ui.dart';

import '../../../core/storage/secure_text_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/stored_failure.dart';
import 'medical_card_controller.dart';

/// Closed until opened, so the details are not on show by default.
class MedicalCardSection extends StatefulWidget {
  const MedicalCardSection({super.key, this.controller});

  final MedicalCardController? controller;

  @override
  State<MedicalCardSection> createState() => _MedicalCardSectionState();
}

class _MedicalCardSectionState extends State<MedicalCardSection> {
  late final _card =
      widget.controller ??
      MedicalCardController(SecureTextStore(MedicalCardController.key));
  final Map<String, String> _edits = {};
  bool _saved = false;

  @override
  void dispose() {
    if (widget.controller == null) _card.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final fields = {
      'name': labels.medName,
      'blood': labels.medBlood,
      'allergies': labels.medAllergies,
      'conditions': labels.medConditions,
      'medication': labels.medMedication,
      'contact': labels.medContact,
    };
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      shape: const Border(),
      title: Text(labels.medTitle),
      subtitle: Text(labels.medPrivate),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _card,
          builder: (context, _) {
            if (_card.failed) return StoredFailure(onRetry: _card.load);
            if (_card.loading) return const LinearProgressIndicator();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final MapEntry(:key, :value) in fields.entries)
                  TextFormField(
                    initialValue: _edits[key] ?? _card.value[key],
                    maxLength: 120,
                    decoration: InputDecoration(labelText: value),
                    onChanged: (text) => setState(() {
                      _edits[key] = text;
                      _saved = false;
                    }),
                  ),
                FilledButton(
                  onPressed: () {
                    _card.save({..._card.value, ..._edits});
                    setState(() => _saved = true);
                  },
                  child: Text(_saved ? labels.medSaved : labels.medSave),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
