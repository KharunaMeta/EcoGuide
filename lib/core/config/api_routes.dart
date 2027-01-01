/// All REST routes in one file (subject to backend confirmation).
/// Paths are relative to AppConfig.apiBaseUrl.
class ApiRoutes {
  ApiRoutes._();

  // Authentication
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';

  // Dashboard
  static const String dashboard = '/dashboard';

  // Waste guide
  static const String categories = '/categories';
  static const String wasteItems = '/waste-items';
  static String wasteItem(String id) => '/waste-items/$id';

  // Recycling centres
  static const String centres = '/centres';
  static String centre(String id) => '/centres/$id';

  // Recycling campaigns (ongoing + upcoming)
  static const String campaigns = '/campaigns';

  // AI scan (multipart: field "image")
  static const String scan = '/scan';
  static String scanAnswer(String id) => '/scan/$id';

  // Reports (multipart on create: fields + file "image")
  static const String reports = '/reports';
  static const String myReports = '/reports/me';
  static String report(String id) => '/reports/$id';

  // Notifications
  static const String notifications = '/notifications';
  static String markNotificationRead(String id) => '/notifications/$id/read';

  // Push notification token of this phone
  static const String devices = '/devices';

  // Collection schedules / reminders
  static const String schedules = '/schedules';

  // Profile
  static const String updateProfile = '/users/me';

  // Activity history
  static const String history = '/history';
}
