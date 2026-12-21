import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_events.dart';
import 'history_models.dart';

abstract class HistoryRepository {
  Future<List<RecyclingActivity>> getActivities();
  Future<void> log(String wasteItemId, ActivityType type);
}

class MockHistoryRepository implements HistoryRepository {
  MockHistoryRepository(this._session, this._events);

  final DemoSession _session;
  final AppEvents _events;
  final Map<String, List<RecyclingActivity>> _byUser = {};
  int _counter = 100;

  List<RecyclingActivity> get _list =>
      _byUser.putIfAbsent(_session.userId, () => MockData.historyFor(demo: _session.isDemoUser));

  @override
  Future<List<RecyclingActivity>> getActivities() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final sorted = [..._list]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<void> log(String wasteItemId, ActivityType type) async {
    _counter++;
    _list.add(RecyclingActivity(
      id: 'a$_counter',
      userId: _session.userId,
      wasteItemId: wasteItemId,
      activityType: type,
      createdAt: DateTime.now(),
    ));
    _events.emit(AppEvent.history);
  }

  int count(ActivityType type) => _list.where((a) => a.activityType == type).length;
}

class ApiHistoryRepository implements HistoryRepository {
  ApiHistoryRepository(this._api, this._events);
  final ApiClient _api;
  final AppEvents _events;

  @override
  Future<List<RecyclingActivity>> getActivities() async {
    final json = await _api.get(ApiRoutes.history) as List<dynamic>;
    return json.map((e) => RecyclingActivity.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> log(String wasteItemId, ActivityType type) async {
    await _api.post(ApiRoutes.history, data: {'wasteItemId': wasteItemId, 'activityType': type.apiValue});
    _events.emit(AppEvent.history);
  }
}
