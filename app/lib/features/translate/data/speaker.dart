import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud with the phone's own voices.
abstract interface class Speaker {
  /// False when the phone has no voice for [language].
  Future<bool> speak(String text, String language, {required bool slow});
  Future<void> stop();
}

class DeviceSpeaker implements Speaker {
  late final _tts = FlutterTts();

  @override
  Future<bool> speak(String text, String language, {required bool slow}) async {
    try {
      if (await _tts.isLanguageAvailable(language) != true) return false;
      await _tts.setLanguage(language);
      await _tts.setSpeechRate(slow ? 0.3 : 0.5);
      await _tts.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Nothing was playing, or speech is unavailable.
    }
  }
}
