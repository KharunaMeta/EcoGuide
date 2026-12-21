import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../history/data/history_models.dart';
import '../../history/data/history_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reports/data/report_repository.dart';
import 'dashboard_models.dart';

abstract class DashboardRepository {
  Future<DashboardData> getDashboard();
}

/// Builds the dashboard from the other mock repositories so every action in the
/// demo (submit a report, log recycling, toggle a reminder) is reflected on Home.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required this.history,
    required this.reports,
    required this.reminders,
  });

  final HistoryRepository history;
  final ReportRepository reports;
  final ReminderRepository reminders;

  @override
  Future<DashboardData> getDashboard() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final activities = await history.getActivities();
    final myReports = await reports.getMyReports();
    final allReminders = await reminders.getReminders();
    final now = DateTime.now();
    final upcoming = allReminders.where((r) => r.isEnabled && r.scheduledDateTime.isAfter(now)).toList();
    final tip = MockData.tips[now.day % MockData.tips.length];
    return DashboardData(
      tipTitle: 'Eco tip of the day',
      tipBody: tip,
      itemsScanned: activities.where((a) => a.activityType == ActivityType.scanned).length,
      confirmedRecycling: activities.where((a) => a.activityType == ActivityType.confirmedRecycling).length,
      reportsSubmitted: myReports.length,
      nextReminder: upcoming.isEmpty ? null : upcoming.first,
    );
  }
}

class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository(this._api);
  final ApiClient _api;

  @override
  Future<DashboardData> getDashboard() async {
    final json = await _api.get(ApiRoutes.dashboard) as Map<String, dynamic>;
    return DashboardData.fromJson(json);
  }
}
