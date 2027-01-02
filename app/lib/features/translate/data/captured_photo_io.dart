import 'dart:io';

Future<void> deletePhoto(String path) async {
  try {
    await File(path).delete();
  } catch (_) {
    // It lives in the app's cache, which the phone clears.
  }
}
