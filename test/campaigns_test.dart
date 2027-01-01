import 'package:ecoguide/core/mock/mock_data.dart';
import 'package:ecoguide/core/network/api_client.dart';
import 'package:ecoguide/core/network/network_info.dart';
import 'package:ecoguide/core/storage/cache_database.dart';
import 'package:ecoguide/core/storage/token_storage.dart';
import 'package:ecoguide/core/utils/app_events.dart';
import 'package:ecoguide/features/campaigns/cubit/campaigns_cubit.dart';
import 'package:ecoguide/features/campaigns/data/campaign_models.dart';
import 'package:ecoguide/features/campaigns/data/campaign_repository.dart';
import 'package:ecoguide/features/notifications/data/notification_models.dart';
import 'package:ecoguide/features/notifications/data/notification_repository.dart';
import 'package:ecoguide/features/recycling_centres/data/centre_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2027, 1, 10, 12);

RecyclingCampaign _campaign(String id, {required Duration startsIn, Duration length = const Duration(hours: 5)}) =>
    RecyclingCampaign(
      id: id,
      title: 'Campaign $id',
      description: '',
      organiser: '',
      locationName: 'Hall',
      latitude: 2.29,
      longitude: 111.83,
      startsAt: _now.add(startsIn),
      endsAt: _now.add(startsIn + length),
      acceptedCategoryIds: const ['ewaste'],
    );

class _NoCache extends CacheDatabase {
  @override
  Future<void> put(String key, Object payload) async {}
}

class _FakeApi extends ApiClient {
  _FakeApi() : super(tokens: InMemoryTokenStorage());
  List<Map<String, dynamic>> notifications = [];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => notifications;
}

Map<String, dynamic> _json(String id, String type, {bool isRead = false, int minute = 0}) => {
      'id': id,
      'title': id,
      'message': '',
      'type': type,
      'isRead': isRead,
      'createdAt': DateTime.utc(2027, 1, 10, 4, minute).toIso8601String(),
      'relatedEntityId': 'x',
    };

void main() {
  test('phase changes exactly at the start and end time', () {
    final c = _campaign('a', startsIn: Duration.zero);
    expect(c.phaseAt(_now.subtract(const Duration(seconds: 1))), CampaignPhase.upcoming);
    expect(c.phaseAt(_now), CampaignPhase.ongoing);
    expect(c.phaseAt(c.endsAt), CampaignPhase.ended);
  });

  test('JSON round trip keeps the same campaign and uses local time', () {
    final c = _campaign('a', startsIn: const Duration(days: 1));
    final copy = RecyclingCampaign.fromJson(c.toJson());
    expect(copy, c);
    expect(copy.startsAt.isUtc, isFalse);
  });

  test('active list: ongoing first, then soonest, ended hidden', () {
    final state = CampaignsState(asOf: _now, campaigns: [
      _campaign('later', startsIn: const Duration(days: 9)),
      _campaign('ended', startsIn: const Duration(days: -3)),
      _campaign('soon', startsIn: const Duration(days: 1)),
      _campaign('on', startsIn: const Duration(hours: -1)),
    ]);
    expect(state.active.map((c) => c.id), ['on', 'soon', 'later']);
  });

  test('real Farley collection: next date only, announced 3 days before and on the day', () async {
    var now = DateTime(2026, 12, 30, 12);
    final session = DemoSession();
    final notifications = MockNotificationRepository(session, AppEvents());
    final titles = <String>[];
    notifications.incoming.listen((n) => titles.add(n.title));
    final repo = MockCampaignRepository(
        network: NetworkInfo(), session: session, notifications: notifications, clock: () => now);

    Future<List<RecyclingCampaign>> shown() async {
      final data = (await repo.getCampaigns()).data;
      await pumpEventQueue();
      return CampaignsState(campaigns: data, asOf: now).active;
    }

    expect(MockData.realCampaigns.every((c) => c.startsAt.weekday == DateTime.sunday && !c.isDemo), isTrue);
    expect((await shown()).map((c) => c.startsAt), [DateTime(2027, 1, 17, 8)]);
    expect(titles, isEmpty);

    now = DateTime(2027, 1, 14, 9);
    await shown();
    expect(titles, ['Recycling campaign coming soon']);

    now = DateTime(2027, 1, 17, 9);
    expect((await shown()).single.phaseAt(now), CampaignPhase.ongoing);
    expect(titles.last, 'Recycling campaign happening now');

    now = DateTime(2027, 1, 17, 11);
    expect((await shown()).single.startsAt, DateTime(2027, 2, 21, 8));
    expect(titles.length, 2);
  });

  test('demo centres are hidden by default, leaving the 5 real ones', () async {
    final repo = CachedCentreRepository(remote: MockCentreRepository(NetworkInfo()), cache: _NoCache());
    final centres = (await repo.getCentres()).data;
    expect(centres.length, 5);
    expect(centres.any((c) => c.isDemo), isFalse);

    int accepting(String id) => centres.where((c) => c.accepts(id)).length;
    for (final id in ['paper', 'plastic', 'glass', 'metal', 'textiles']) {
      expect(accepting(id), 4, reason: id);
    }
    expect(accepting('ewaste'), 5);
    for (final id in ['organic', 'hazardous', 'general']) {
      expect(accepting(id), 0, reason: id);
    }
  });

  test('demo mode announces each phase once per user', () async {
    var now = _now;
    final session = DemoSession();
    final notifications = MockNotificationRepository(session, AppEvents());
    final popups = <AppNotification>[];
    notifications.incoming.listen(popups.add);
    final repo = MockCampaignRepository(
      network: NetworkInfo(),
      session: session,
      notifications: notifications,
      clock: () => now,
      campaigns: [
        _campaign('on', startsIn: const Duration(hours: -1)),
        _campaign('soon', startsIn: const Duration(days: 2)),
        _campaign('far', startsIn: const Duration(days: 12)),
      ],
    );

    await repo.getCampaigns();
    await repo.getCampaigns();
    await pumpEventQueue();
    expect(popups.map((n) => n.relatedEntityId), ['soon', 'on']);
    expect(popups.every((n) => n.type == NotificationType.campaign), isTrue);

    now = _now.add(const Duration(days: 2, hours: 1)); // "soon" has started
    await repo.getCampaigns();
    await pumpEventQueue();
    expect(popups.length, 3);
    expect(popups.last.title, contains('happening now'));

    session.userId = 'another-user';
    await repo.getCampaigns();
    await pumpEventQueue();
    expect(popups.length, 4);
  });

  test('backend mode: polling pops up unread campaigns, then anything new, once', () async {
    final api = _FakeApi();
    final repo = ApiNotificationRepository(api);
    final popups = <String>[];
    repo.incoming.listen((n) => popups.add(n.id));

    api.notifications = [_json('old-report', 'report_update', minute: 5), _json('campaign', 'campaign')];
    await repo.getNotifications();
    await repo.getNotifications();
    await pumpEventQueue();
    expect(popups, ['campaign']);

    api.notifications = [
      _json('new-report', 'report_update', minute: 9),
      _json('read-elsewhere', 'campaign', isRead: true, minute: 10),
      ...api.notifications,
    ];
    await repo.getNotifications();
    await pumpEventQueue();
    expect(popups, ['campaign', 'new-report']);
  });
}
