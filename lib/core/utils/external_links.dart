import 'package:url_launcher/url_launcher.dart';

class ExternalLinks {
  ExternalLinks._();

  /// Opens turn-by-turn directions in an installed maps app or the browser.
  /// Uses the public Google Maps URL scheme, which needs no API key.
  /// Returns false when nothing could handle the link.
  static Future<bool> openDirections(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
