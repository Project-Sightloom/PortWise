import 'package:flutter/foundation.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../domain/translation_engine.dart';

/// Google ML Kit. Text is processed on the phone; only language downloads and
/// the SDK's own usage metrics use the network.
class MlKitTranslationEngine implements TranslationEngine {
  late final _models = OnDeviceTranslatorModelManager();

  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<bool> isDownloaded(String language) =>
      _models.isModelDownloaded(language);

  @override
  Future<bool> download(String language, {required bool wifiOnly}) =>
      _models.downloadModel(language, isWifiRequired: wifiOnly);

  @override
  Future<void> remove(String language) => _models.deleteModel(language);

  @override
  Future<String> translate(String text, String from, String to) async {
    final translator = OnDeviceTranslator(
      sourceLanguage: _language(from),
      targetLanguage: _language(to),
    );
    try {
      return await translator.translateText(text);
    } finally {
      await translator.close();
    }
  }

  @override
  Future<String?> identify(String text) async {
    final identifier = LanguageIdentifier(confidenceThreshold: 0.5);
    try {
      final code = await identifier.identifyLanguage(text);
      return code == identifier.undeterminedLanguageCode ? null : code;
    } finally {
      await identifier.close();
    }
  }

  static TranslateLanguage _language(String code) =>
      TranslateLanguage.values.firstWhere((value) => value.bcpCode == code);
}
