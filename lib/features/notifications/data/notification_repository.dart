import 'dart:async';

import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_events.dart';
import 'notification_models.dart';

abstract class NotificationRepository {
  Future<List<AppNotification>> getNotifications();
  Future<void> markRead(String id);
  Future<void> markAllRead();

  /// Notifications that arrive while the app is running (FCM `onMessage`,
  /// local reminders, or simulated status changes in demo mode). The app shows
  /// them as in-app toasts.
  Stream<AppNotification> get incoming;
}

class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository(this._session, this._events);

  final DemoSession _session;
  final AppEvents _events;
  final Map<String, List<AppNotification>> _byUser = {};
  final StreamController<AppNotification> _incoming = StreamController<AppNotification>.broadcast();
  int _counter = 100;

  List<AppNotification> get _list => _byUser.putIfAbsent(
        _session.userId,
        () => MockData.notificationsFor(demo: _session.isDemoUser, firstName: _session.firstName),
      );

  @override
  Stream<AppNotification> get incoming => _incoming.stream;

  @override
  Future<List<AppNotification>> getNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final sorted = [..._list]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<void> markRead(String id) async {
    final i = _list.indexWhere((n) => n.id == id);
    if (i >= 0) _list[i] = _list[i].copyWith(isRead: true);
    _events.emit(AppEvent.notifications);
  }

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _list.length; i++) {
      _list[i] = _list[i].copyWith(isRead: true);
    }
    _events.emit(AppEvent.notifications);
  }

  /// Used by other mock repositories / demo tools to push a notification.
  void push({
    required String title,
    required String message,
    required NotificationType type,
    String? relatedEntityId,
  }) {
    _counter++;
    final n = AppNotification(
      id: 'n$_counter',
      title: title,
      message: message,
      type: type,
      isRead: false,
      createdAt: DateTime.now(),
      relatedEntityId: relatedEntityId,
    );
    _list.add(n);
    _events.emit(AppEvent.notifications);
    _incoming.add(n);
  }
}

class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._api);
  final ApiClient _api;

  /// Feed this controller from FirebaseMessaging.onMessage once FCM is set up.
  final StreamController<AppNotification> incomingController = StreamController<AppNotification>.broadcast();

  @override
  Stream<AppNotification> get incoming => incomingController.stream;

  final Set<String> _seenIds = {};
  bool _firstLoad = true;

  @override
  Future<List<AppNotification>> getNotifications() async {
    final list = await _fetch();
    _announceNew(list);
    return list;
  }

  /// Shows a pop-up for the newest notification that arrived since the last
  /// refresh. Right after opening the app only campaigns pop up, so old unread
  /// items do not. Works without FCM; both can be used together.
  void _announceNew(List<AppNotification> list) {
    final fresh = list.where((n) => !n.isRead && !_seenIds.contains(n.id));
    final candidates = (_firstLoad ? fresh.where((n) => n.type == NotificationType.campaign) : fresh).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (candidates.isNotEmpty) incomingController.add(candidates.first);
    _seenIds.addAll(list.map((n) => n.id));
    _firstLoad = false;
  }

  Future<List<AppNotification>> _fetch() async {
    final json = await _api.get(ApiRoutes.notifications) as List<dynamic>;
    return json.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> markRead(String id) async {
    await _api.patch(ApiRoutes.markNotificationRead(id));
  }

  @override
  Future<void> markAllRead() async {
    final all = await _fetch();
    for (final n in all.where((n) => !n.isRead)) {
      await markRead(n.id);
    }
  }
}
