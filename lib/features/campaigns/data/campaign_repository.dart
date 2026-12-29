import '../../../core/config/api_routes.dart';
import '../../../core/config/app_config.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/cache_database.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/formatters.dart';
import '../../notifications/data/notification_models.dart';
import '../../notifications/data/notification_repository.dart';
import 'campaign_models.dart';

abstract class CampaignRepository {
  /// Ongoing and upcoming campaigns.
  Future<DataResult<List<RecyclingCampaign>>> getCampaigns();
}

/// Demo mode. Also plays the server's part and notifies the user about
/// campaigns (the real backend does this in services/campaigns.js).
class MockCampaignRepository implements CampaignRepository {
  MockCampaignRepository({
    required NetworkInfo network,
    required DemoSession session,
    required MockNotificationRepository notifications,
    List<RecyclingCampaign>? campaigns,
    DateTime Function() clock = DateTime.now,
  })  : _network = network,
        _session = session,
        _notifications = notifications,
        _campaigns = campaigns ??
            [
              ...MockData.realCampaigns,
              if (AppConfig.showSampleData) ...MockData.campaigns(clock()),
            ],
        _clock = clock;

  final NetworkInfo _network;
  final DemoSession _session;
  final MockNotificationRepository _notifications;
  final List<RecyclingCampaign> _campaigns;
  final DateTime Function() _clock;

  /// "user/campaign/phase" already announced, so each is sent only once.
  final Set<String> _announced = {};

  @override
  Future<DataResult<List<RecyclingCampaign>>> getCampaigns() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!_network.isOnline) throw const OfflineException();
    final now = _clock();
    _announceDue(now);
    return DataResult([
      for (final c in _campaigns)
        if (c.phaseAt(now) != CampaignPhase.ended) c,
    ]);
  }

  void _announceDue(DateTime now) {
    // Ongoing last: the newest notification is the one shown as a pop-up.
    for (final phase in [CampaignPhase.upcoming, CampaignPhase.ongoing]) {
      for (final c in _campaigns.where((c) => c.phaseAt(now) == phase)) {
        final ongoing = phase == CampaignPhase.ongoing;
        if (!ongoing && c.startsAt.difference(now) > AppConfig.campaignLeadTime) continue;
        if (!_announced.add('${_session.userId}/${c.id}/${phase.name}')) continue;
        _notifications.push(
          title: ongoing ? 'Recycling campaign happening now' : 'Recycling campaign coming soon',
          message: ongoing
              ? '${c.title} is on until ${EcoFormat.dateTime(c.endsAt)} at ${c.locationName}.'
              : '${c.title} starts ${EcoFormat.dateTime(c.startsAt)} at ${c.locationName}.',
          type: NotificationType.campaign,
          relatedEntityId: c.id,
        );
      }
    }
  }
}

class ApiCampaignRepository implements CampaignRepository {
  ApiCampaignRepository(this._api);
  final ApiClient _api;

  @override
  Future<DataResult<List<RecyclingCampaign>>> getCampaigns() async {
    final json = await _api.get(ApiRoutes.campaigns) as List<dynamic>;
    return DataResult(json.map((e) => RecyclingCampaign.fromJson(e as Map<String, dynamic>)).toList());
  }
}

class CachedCampaignRepository implements CampaignRepository {
  CachedCampaignRepository({required this.remote, required this.cache});
  final CampaignRepository remote;
  final CacheDatabase cache;

  static const _key = 'recycling_campaigns';

  @override
  Future<DataResult<List<RecyclingCampaign>>> getCampaigns() async {
    try {
      final result = await remote.getCampaigns();
      await cache.put(_key, result.data.map((e) => e.toJson()).toList());
      return DataResult(result.data, syncedAt: DateTime.now());
    } on AppException {
      final entry = await cache.get(_key);
      if (entry == null) rethrow;
      final list = (entry.payload as List).map((e) => RecyclingCampaign.fromJson(e as Map<String, dynamic>)).toList();
      return DataResult(list, fromCache: true, syncedAt: entry.updatedAt);
    }
  }
}
