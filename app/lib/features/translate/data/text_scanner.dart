import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// The two scripts bundled with the app.
enum ScanScript { latin, devanagari }

/// Reads the text in a photo file, on the phone.
typedef TextScanner = Future<String> Function(String path, ScanScript script);

Future<String> scanText(String path, ScanScript script) async {
  final recognizer = TextRecognizer(
    script: switch (script) {
      ScanScript.latin => TextRecognitionScript.latin,
      // The package spells it this way.
      ScanScript.devanagari => TextRecognitionScript.devanagiri,
    },
  );
  try {
    final result = await recognizer.processImage(InputImage.fromFilePath(path));
    return result.text;
  } finally {
    await recognizer.close();
  }
}
