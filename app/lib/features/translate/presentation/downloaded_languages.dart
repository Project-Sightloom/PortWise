import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/translate_languages.dart';
import '../domain/translation_engine.dart';

/// Lists the languages on this phone and frees their space.
class DownloadedLanguages extends StatefulWidget {
  const DownloadedLanguages({super.key, required this.engine});

  final TranslationEngine engine;

  @override
  State<DownloadedLanguages> createState() => _DownloadedLanguagesState();
}

class _DownloadedLanguagesState extends State<DownloadedLanguages> {
  List<String> _codes = const [];
  bool _busy = false;
  bool _failed = false;

  Future<void> _load({String? remove}) async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      if (remove != null) await widget.engine.remove(remove);
      final codes = [
        for (final code in translateLanguages.keys)
          // English comes with the translator and cannot be removed.
          if (code != 'en' && await widget.engine.isDownloaded(code)) code,
      ];
      if (mounted) setState(() => _codes = codes);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      shape: const Border(),
      title: Text(labels.trDownloaded),
      onExpansionChanged: (open) {
        if (open) _load();
      },
      children: [
        if (_busy) const LinearProgressIndicator(),
        if (_failed) Text(labels.trFailed),
        if (!_busy && !_failed && _codes.isEmpty) Text(labels.savedNone),
        for (final code in _codes)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(translateLanguages[code]!),
            trailing: IconButton(
              tooltip: labels.trRemove,
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : () => _load(remove: code),
            ),
          ),
      ],
    );
  }
}
