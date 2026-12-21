import 'package:shared_preferences/shared_preferences.dart';

/// Small wrapper around SharedPreferences for non-sensitive settings.
class PrefsStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<PrefsStore> create() async => PrefsStore(await SharedPreferences.getInstance());

  bool get onboardingSeen => _prefs.getBool('onboarding_seen') ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool('onboarding_seen', true);

  List<String> get recentSearches => _prefs.getStringList('recent_searches') ?? const [];
  Future<void> setRecentSearches(List<String> v) => _prefs.setStringList('recent_searches', v);

  bool flag(String key, {bool defaultValue = true}) => _prefs.getBool(key) ?? defaultValue;
  Future<void> setFlag(String key, bool value) => _prefs.setBool(key, value);

  static const prefCollectionReminders = 'pref_collection_reminders';
  static const prefReportUpdates = 'pref_report_updates';
  static const prefAnnouncements = 'pref_announcements';
}
