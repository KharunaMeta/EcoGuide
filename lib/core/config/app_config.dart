/// Single place for environment configuration.
///
/// Override at build/run time without touching source code:
///   flutter run --dart-define=USE_MOCK_DATA=false \
///               --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
///
/// No API keys live here. Google Maps / Firebase / Gemini credentials must be
/// supplied through the Android manifest placeholders, google-services.json or
/// the backend (Gemini is called server-side by `POST /scan`). See
/// docs/BACKEND_INTEGRATION.md.
class AppConfig {
  AppConfig._();

  static const String appName = 'EcoGuide';
  static const String fullTitle = 'EcoGuide — Smart Recycling & Disposal Assistant';
  static const String tagline = 'Small steps, greener tomorrow.';
  static const String interfaceTagline = 'Know what to recycle. Know where to go.';
  static const String version = '1.0.0';

  /// true  -> mock repositories + demonstration data (default, no backend needed)
  /// false -> real REST repositories talking to [apiBaseUrl]
  static const bool useMockData =
      bool.fromEnvironment('USE_MOCK_DATA', defaultValue: true);

  /// Also show the demo centres and sample campaigns (not real places or events),
  /// e.g. to present an ongoing campaign: --dart-define=SHOW_SAMPLE_DATA=true
  static const bool showSampleData = bool.fromEnvironment('SHOW_SAMPLE_DATA');

  /// 10.0.2.2 is the Android emulator's alias for the host machine's localhost.
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api');

  /// Web admin panel (the admin/ folder, hosted on Netlify). Change this if the site is renamed.
  static const String adminPanelUrl = 'https://magical-sundae-f958f5.netlify.app';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 60);

  /// Reference point (approximate Sibu town centre) used when the device is not
  /// near Sibu, e.g. an emulator located in another country.
  static const double referenceLat = 2.2873;
  static const double referenceLng = 111.8305;
  static const String defaultLocationLabel = 'Sibu, Sarawak';
  static const double demoAreaRadiusKm = 100;

  /// Android application id; OpenStreetMap asks apps to identify themselves.
  static const String androidPackage = 'com.ecoguide.ecoguide';

  /// Map tiles. OpenStreetMap's public server is fine for development and small
  /// demos; use another provider (e.g. --dart-define=MAP_TILE_URL=...) for a real launch.
  static const String mapTileUrl =
      String.fromEnvironment('MAP_TILE_URL', defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');

  /// Demo mode: announce a campaign this long before it starts. The backend has
  /// its own setting, CAMPAIGN_LEAD_HOURS.
  static const Duration campaignLeadTime = Duration(hours: 72);

  /// How often campaigns and notifications are refreshed while the app is open.
  static const Duration refreshInterval = Duration(minutes: 1);

  static const int maxImageBytes = 10 * 1024 * 1024;
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp', 'heic'];

  static const String demoEmail = 'alex@ecoguide.demo';
  static const String demoPassword = 'Eco12345';
}
