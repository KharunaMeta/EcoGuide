import '../core/config/app_config.dart';
import '../core/mock/mock_data.dart';
import '../core/network/api_client.dart';
import '../core/network/network_info.dart';
import '../core/notifications/push_service.dart';
import '../core/permissions/permission_service.dart';
import '../core/storage/cache_database.dart';
import '../core/storage/prefs_store.dart';
import '../core/storage/token_storage.dart';
import '../core/utils/app_events.dart';
import '../features/authentication/data/auth_repository.dart';
import '../features/campaigns/data/campaign_repository.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/history/data/history_repository.dart';
import '../features/notifications/data/notification_repository.dart';
import '../features/recycling_centres/data/centre_repository.dart';
import '../features/reminders/data/reminder_repository.dart';
import '../features/reports/data/report_repository.dart';
import '../features/scanner/data/scanner_repository.dart';
import '../features/waste_guide/data/waste_repository.dart';

/// Single place where repositories are chosen.
///
/// AppConfig.useMockData == true  -> mock repositories (default, no backend)
/// AppConfig.useMockData == false -> Api*Repository classes (Node.js backend)
///
/// Screens and Cubits only ever see the abstract repository interfaces, so
/// switching modes needs no UI changes.
class AppDependencies {
  AppDependencies._({
    required this.tokens,
    required this.network,
    required this.cache,
    required this.prefs,
    required this.events,
    required this.permissions,
    required this.location,
    required this.images,
    required this.auth,
    required this.dashboard,
    required this.wasteGuide,
    required this.centres,
    required this.campaigns,
    required this.scanner,
    required this.reports,
    required this.notifications,
    required this.reminders,
    required this.history,
    this.api,
    this.push,
  });

  final TokenStorage tokens;
  final NetworkInfo network;
  final CacheDatabase cache;
  final PrefsStore prefs;
  final AppEvents events;
  final PermissionService permissions;
  final LocationService location;
  final ImageService images;
  final ApiClient? api;

  /// Firebase push; null in demo mode.
  final PushService? push;

  final AuthRepository auth;
  final DashboardRepository dashboard;
  final WasteGuideRepository wasteGuide;
  final CentreRepository centres;
  final CampaignRepository campaigns;
  final ScannerRepository scanner;
  final ReportRepository reports;
  final NotificationRepository notifications;
  final ReminderRepository reminders;
  final HistoryRepository history;

  static Future<AppDependencies> create() async {
    final prefs = await PrefsStore.create();
    final network = NetworkInfo();
    await network.init();
    final cache = CacheDatabase();
    final events = AppEvents();
    final tokens = SecureTokenStorage();
    final permissions = PermissionService();
    final location = LocationService();
    final images = ImageService(permissions);

    if (AppConfig.useMockData) {
      final session = DemoSession();
      final notifications = MockNotificationRepository(session, events);
      final history = MockHistoryRepository(session, events);
      final reminders = MockReminderRepository(session, events);
      final reports = MockReportRepository(
        session: session,
        network: network,
        events: events,
        notifications: notifications,
      );
      return AppDependencies._(
        tokens: tokens,
        network: network,
        cache: cache,
        prefs: prefs,
        events: events,
        permissions: permissions,
        location: location,
        images: images,
        auth: MockAuthRepository(tokens, session),
        dashboard: MockDashboardRepository(history: history, reports: reports, reminders: reminders),
        wasteGuide: CachedWasteGuideRepository(remote: MockWasteGuideRepository(network), cache: cache),
        centres: CachedCentreRepository(remote: MockCentreRepository(network), cache: cache),
        campaigns: CachedCampaignRepository(
          remote: MockCampaignRepository(network: network, session: session, notifications: notifications),
          cache: cache,
        ),
        scanner: MockScannerRepository(network),
        reports: reports,
        notifications: notifications,
        reminders: reminders,
        history: history,
      );
    }

    final api = ApiClient(tokens: tokens);
    final push = PushService(api, events);
    await push.init();
    return AppDependencies._(
      tokens: tokens,
      network: network,
      cache: cache,
      prefs: prefs,
      events: events,
      permissions: permissions,
      location: location,
      images: images,
      api: api,
      push: push,
      auth: ApiAuthRepository(api, tokens),
      dashboard: ApiDashboardRepository(api),
      wasteGuide: CachedWasteGuideRepository(remote: ApiWasteGuideRepository(api), cache: cache),
      centres: CachedCentreRepository(remote: ApiCentreRepository(api), cache: cache),
      campaigns: CachedCampaignRepository(remote: ApiCampaignRepository(api), cache: cache),
      scanner: ApiScannerRepository(api),
      reports: ApiReportRepository(api, events),
      notifications: ApiNotificationRepository(api),
      reminders: ApiReminderRepository(api, events),
      history: ApiHistoryRepository(api, events),
    );
  }

  void dispose() {
    network.dispose();
    events.dispose();
  }
}
