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

  /// 10.0.2.2 is the Android emulator's alias for the host machine's localhost.
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000/api');

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Reference point (approximate Sibu town centre) used when the device is not
  /// near Sibu, e.g. an emulator located in another country.
  static const double referenceLat = 2.2873;
  static const double referenceLng = 111.8305;
  static const String defaultLocationLabel = 'Sibu, Sarawak';
  static const double demoAreaRadiusKm = 100;

  static const int maxImageBytes = 10 * 1024 * 1024;
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp', 'heic'];

  static const String demoEmail = 'alex@ecoguide.demo';
  static const String demoPassword = 'Eco12345';
}
