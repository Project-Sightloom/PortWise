import 'captured_photo_stub.dart'
    if (dart.library.io) 'captured_photo_io.dart'
    as platform;

/// Removes a photo taken only to read its text.
Future<void> deletePhoto(String path) => platform.deletePhoto(path);
