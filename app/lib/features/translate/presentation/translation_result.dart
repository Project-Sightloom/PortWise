import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../data/speaker.dart';
import '../domain/translate_languages.dart';
import 'large_text_view.dart';

/// A machine translation with its warning, credit and playback.
class TranslationResult extends StatefulWidget {
  const TranslationResult({
    super.key,
    required this.text,
    required this.language,
    required this.speaker,
    required this.onCopy,
  });

  final String text;
  final String language;
  final Speaker speaker;
  final Future<void> Function() onCopy;

  @override
  State<TranslationResult> createState() => _TranslationResultState();
}

class _TranslationResultState extends State<TranslationResult> {
  bool _slow = false;
  bool _noVoice = false;
  bool _copied = false;

  Future<void> _speak() async {
    final spoken = await widget.speaker.speak(
      widget.text,
      widget.language,
      slow: _slow,
    );
    if (mounted) setState(() => _noVoice = !spoken);
  }

  TextDirection get _direction => rightToLeftLanguages.contains(widget.language)
      ? TextDirection.rtl
      : TextDirection.ltr;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: SelectableText(
                widget.text,
                style: theme.textTheme.headlineSmall,
                textDirection: _direction,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(labels.trMachine, style: theme.textTheme.bodySmall),
            // Required wherever ML Kit translations are shown.
            Text('Google Translate', style: theme.textTheme.labelSmall),
            Wrap(
              spacing: AppSpacing.small,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: _speak,
                  icon: const Icon(Icons.volume_up_outlined),
                  label: Text(labels.trSpeak),
                ),
                FilterChip(
                  label: Text(labels.trSlow),
                  selected: _slow,
                  onSelected: (value) => setState(() => _slow = value),
                ),
                TextButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) =>
                        LargeTextView(text: widget.text, direction: _direction),
                  ),
                  icon: const Icon(Icons.fullscreen),
                  label: Text(labels.trShowLarge),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await widget.onCopy();
                    if (mounted) setState(() => _copied = true);
                  },
                  icon: const Icon(Icons.copy),
                  label: Text(_copied ? labels.copied : labels.trCopy),
                ),
              ],
            ),
            if (_noVoice) Text(labels.trNoVoice),
          ],
        ),
      ),
    );
  }
}
