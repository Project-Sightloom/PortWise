import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/status_panel.dart';
import '../data/ml_kit_translation_engine.dart';
import '../data/speaker.dart';
import '../domain/translate_languages.dart';
import '../domain/translation_engine.dart';
import 'downloaded_languages.dart';
import 'translation_result.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key, this.engine, this.speaker});

  final TranslationEngine? engine;
  final Speaker? speaker;

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  late final _engine = widget.engine ?? MlKitTranslationEngine();
  late final _speaker = widget.speaker ?? DeviceSpeaker();
  final _input = TextEditingController();

  /// Null means detect the language.
  String? _from;
  String _to = 'en';
  bool _mobileData = false;
  bool _busy = false;
  String? _result;
  String? _resultLanguage;
  String? _message;

  /// Languages to download before translating.
  List<String> _missing = const [];

  @override
  void dispose() {
    unawaited(_speaker.stop());
    _input.dispose();
    super.dispose();
  }

  void _clearResult() => setState(() {
    _result = null;
    _message = null;
    _missing = const [];
  });

  Future<void> _run(Future<void> Function() work) async {
    final labels = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await work();
    } catch (_) {
      if (mounted) setState(() => _message = labels.trFailed);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _translate() => _run(() async {
    final labels = AppLocalizations.of(context);
    final text = _input.text.trim();
    final from = _from ?? await _engine.identify(text);
    if (!mounted) return;
    if (from == null || !translateLanguages.containsKey(from)) {
      setState(() => _message = labels.trNotDetected);
      return;
    }
    final missing = [
      for (final code in {from, _to})
        if (!await _engine.isDownloaded(code)) code,
    ];
    if (missing.isNotEmpty) {
      if (mounted) setState(() => _missing = missing);
      return;
    }
    final result = await _engine.translate(text, from, _to);
    if (!mounted) return;
    setState(() {
      _missing = const [];
      _result = result;
      _resultLanguage = _to;
    });
  });

  Future<void> _download() => _run(() async {
    final labels = AppLocalizations.of(context);
    for (final code in _missing) {
      if (!await _engine.download(code, wifiOnly: !_mobileData)) {
        if (mounted) setState(() => _message = labels.trDownloadFailed);
        return;
      }
    }
    if (!mounted) return;
    setState(() => _missing = const []);
    await _translate();
  });

  void _swap() {
    final from = _from;
    if (from == null) return;
    setState(() {
      _from = _to;
      _to = from;
      if (_result case final result?) _input.text = result;
      _result = null;
      _missing = const [];
    });
  }

  void _scan() => Navigator.pushNamed(
    context,
    AppRouter.scan,
    arguments: (String text) {
      if (!mounted) return;
      _input.text = text;
      _clearResult();
    },
  );

  List<DropdownMenuItem<String?>> _items([String? detect]) => [
    if (detect != null) DropdownMenuItem(value: null, child: Text(detect)),
    for (final MapEntry(:key, :value) in translateLanguages.entries)
      DropdownMenuItem(value: key, child: Text(value)),
  ];

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    const gap = SizedBox(height: AppSpacing.section);
    return Scaffold(
      body: ReadingBody(
        title: labels.trTitle,
        actions: const [SosButton()],
        child: !_engine.supported
            ? StatusPanel(
                icon: const Icon(Icons.translate),
                title: labels.trUnsupported,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String?>(
                    itemHeight: null,
                    key: ValueKey('from $_from'),
                    initialValue: _from,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: labels.trFrom),
                    items: _items(labels.trDetect),
                    onChanged: (value) {
                      _from = value;
                      _clearResult();
                    },
                  ),
                  Align(
                    child: IconButton(
                      tooltip: labels.trSwap,
                      onPressed: _from == null || _busy ? null : _swap,
                      icon: const Icon(Icons.swap_vert),
                    ),
                  ),
                  DropdownButtonFormField<String?>(
                    itemHeight: null,
                    key: ValueKey('to $_to'),
                    initialValue: _to,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: labels.trTo),
                    items: _items(),
                    onChanged: (value) {
                      _to = value ?? _to;
                      _clearResult();
                    },
                  ),
                  gap,
                  TextField(
                    controller: _input,
                    minLines: 3,
                    maxLines: 8,
                    maxLength: 2000,
                    decoration: InputDecoration(labelText: labels.trText),
                    onChanged: (_) => _clearResult(),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _scan,
                    icon: const Icon(Icons.document_scanner_outlined),
                    label: Text(labels.trScan),
                  ),
                  gap,
                  ValueListenableBuilder(
                    valueListenable: _input,
                    builder: (context, value, _) => FilledButton(
                      onPressed: _busy || value.text.trim().isEmpty
                          ? null
                          : _translate,
                      child: Text(labels.trTranslate),
                    ),
                  ),
                  if (_busy) const LinearProgressIndicator(),
                  if (_message case final message?)
                    Semantics(liveRegion: true, child: Text(message)),
                  if (_missing.isNotEmpty) ...[
                    gap,
                    Text(
                      labels.trNeedsDownload(
                        _missing
                            .map((code) => translateLanguages[code])
                            .join(', '),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(labels.trMobileData),
                      value: _mobileData,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _mobileData = value),
                    ),
                    OutlinedButton(
                      onPressed: _busy ? null : _download,
                      child: Text(labels.trDownload),
                    ),
                  ],
                  if (_result case final result?) ...[
                    gap,
                    TranslationResult(
                      text: result,
                      language: _resultLanguage!,
                      speaker: _speaker,
                      onCopy: () =>
                          Clipboard.setData(ClipboardData(text: result)),
                    ),
                  ],
                  gap,
                  DownloadedLanguages(engine: _engine),
                  gap,
                  Text(
                    labels.trPrivacy,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
      ),
    );
  }
}
