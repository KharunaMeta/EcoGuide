import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/app_events.dart';
import 'reminder_models.dart';

abstract class ReminderRepository {
  Future<List<CollectionReminder>> getReminders();
  Future<void> setEnabled(String id, bool enabled);
  Future<CollectionReminder> addPersonal({required String title, required DateTime when, String category});
  Future<void> remove(String id);
}

class MockReminderRepository implements ReminderRepository {
  MockReminderRepository(this._session, this._events);

  final DemoSession _session;
  final AppEvents _events;
  final Map<String, List<CollectionReminder>> _byUser = {};
  int _counter = 10;

  List<CollectionReminder> get _list =>
      _byUser.putIfAbsent(_session.userId, () => MockData.remindersFor(demo: _session.isDemoUser));

  @override
  Future<List<CollectionReminder>> getReminders() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final sorted = [..._list]..sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
    return sorted;
  }

  @override
  Future<void> setEnabled(String id, bool enabled) async {
    final i = _list.indexWhere((r) => r.id == id);
    if (i >= 0) _list[i] = _list[i].copyWith(isEnabled: enabled);
    _events.emit(AppEvent.reminders);
  }

  @override
  Future<CollectionReminder> addPersonal({
    required String title,
    required DateTime when,
    String category = 'Personal',
  }) async {
    _counter++;
    final reminder = CollectionReminder(
      id: 'rem$_counter',
      title: title,
      scheduledDateTime: when,
      category: category,
      isEnabled: true,
      source: ReminderSource.personal,
    );
    _list.add(reminder);
    _events.emit(AppEvent.reminders);
    return reminder;
  }

  @override
  Future<void> remove(String id) async {
    _list.removeWhere((r) => r.id == id);
    _events.emit(AppEvent.reminders);
  }
}

/// Real API: schedules come from GET /schedules. Personal reminders are kept
/// on-device until the backend defines an endpoint for them (see docs).
class ApiReminderRepository implements ReminderRepository {
  ApiReminderRepository(this._api, this._events);
  final ApiClient _api;
  final AppEvents _events;
  final List<CollectionReminder> _personal = [];
  final Map<String, bool> _overrides = {};
  int _counter = 0;

  @override
  Future<List<CollectionReminder>> getReminders() async {
    final json = await _api.get(ApiRoutes.schedules) as List<dynamic>;
    final remote = json
        .map((e) => CollectionReminder.fromJson(e as Map<String, dynamic>))
        .map((r) => _overrides.containsKey(r.id) ? r.copyWith(isEnabled: _overrides[r.id]) : r);
    return [...remote, ..._personal]..sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
  }

  @override
  Future<void> setEnabled(String id, bool enabled) async {
    _overrides[id] = enabled;
    final i = _personal.indexWhere((r) => r.id == id);
    if (i >= 0) _personal[i] = _personal[i].copyWith(isEnabled: enabled);
    _events.emit(AppEvent.reminders);
  }

  @override
  Future<CollectionReminder> addPersonal({
    required String title,
    required DateTime when,
    String category = 'Personal',
  }) async {
    _counter++;
    final r = CollectionReminder(
      id: 'local-$_counter',
      title: title,
      scheduledDateTime: when,
      category: category,
      isEnabled: true,
      source: ReminderSource.personal,
    );
    _personal.add(r);
    _events.emit(AppEvent.reminders);
    return r;
  }

  @override
  Future<void> remove(String id) async {
    _personal.removeWhere((r) => r.id == id);
    _events.emit(AppEvent.reminders);
  }
}
