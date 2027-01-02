/// On-device translation. Languages are BCP 47 codes such as "en".
abstract interface class TranslationEngine {
  /// False where no on-device translator exists, such as in a browser.
  bool get supported;

  Future<bool> isDownloaded(String language);

  /// Returns false if the download did not finish.
  Future<bool> download(String language, {required bool wifiOnly});

  /// Frees the space a downloaded language uses.
  Future<void> remove(String language);

  Future<String> translate(String text, String from, String to);

  /// The language of [text], or null when it cannot be told.
  Future<String?> identify(String text);
}
