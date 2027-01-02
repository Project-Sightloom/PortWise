import 'package:url_launcher/url_launcher.dart';

/// The address if it is a secure website, otherwise null.
Uri? secureWebsite(String? link) {
  final uri = Uri.tryParse(link ?? '');
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? uri
      : null;
}

/// Opens the browser. False if that was not possible.
Future<bool> openWebsite(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
