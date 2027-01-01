import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';

class ExternalLinks {
  ExternalLinks._();

  /// Opens the web admin panel in the browser. Returns false when it could not open.
  static Future<bool> openAdminPanel() async {
    try {
      return await launchUrl(Uri.parse(AppConfig.adminPanelUrl), mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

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
