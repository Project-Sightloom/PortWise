import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's dialler with the number filled in. The user places the
/// call; the app never calls by itself.
typedef Dialer = Future<bool> Function(String number);

Future<bool> openDialer(String number) async {
  try {
    return await launchUrl(Uri(scheme: 'tel', path: number));
  } catch (_) {
    return false;
  }
}
