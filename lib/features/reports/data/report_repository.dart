import 'dart:async';

import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/utils/app_events.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../notifications/data/notification_models.dart';
import '../../notifications/data/notification_repository.dart';
import 'report_models.dart';

class NewReport {
  const NewReport({
    required this.category,
    required this.description,
    required this.locationDescription,
    required this.imagePath,
    this.latitude,
    this.longitude,
  });

  final ReportCategory category;
  final String description;
  final String locationDescription;
  final String imagePath;
  final double? latitude;
  final double? longitude;
}

abstract class ReportRepository {
  Future<List<WasteReport>> getMyReports();
  Future<WasteReport> submit(NewReport report);
}

class MockReportRepository implements ReportRepository {
  MockReportRepository({
    required DemoSession session,
    required NetworkInfo network,
    required AppEvents events,
    required MockNotificationRepository notifications,
  })  : _session = session,
        _network = network,
        _events = events,
        _notifications = notifications;

  final DemoSession _session;
  final NetworkInfo _network;
  final AppEvents _events;
  final MockNotificationRepository _notifications;
  final Map<String, List<WasteReport>> _byUser = {};
  int _counter = 1040;

  List<WasteReport> get _list =>
      _byUser.putIfAbsent(_session.userId, () => MockData.reportsFor(demo: _session.isDemoUser));

  @override
  Future<List<WasteReport>> getMyReports() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final sorted = [..._list]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<WasteReport> submit(NewReport r) async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!_network.isOnline) throw const OfflineException('Reports need an internet connection. Please reconnect and try again.');
    _counter++;
    final now = DateTime.now();
    final report = WasteReport(
      id: 'ECO-$_counter',
      userId: _session.userId,
      category: r.category,
      description: r.description,
      locationDescription: r.locationDescription,
      imageUrl: r.imagePath,
      latitude: r.latitude,
      longitude: r.longitude,
      status: ReportStatus.submitted,
      createdAt: now,
      updatedAt: now,
    );
    _list.add(report);
    _events.emit(AppEvent.reports);
    _notifications.push(
      title: 'Report submitted',
      message: 'Your report ${report.reference} has been submitted for review.',
      type: NotificationType.reportUpdate,
      relatedEntityId: report.id,
    );
    _simulateReview(report.id);
    return report;
  }

  /// DEMO ONLY: pretends an administrator picks the report up, so the
  /// asynchronous notification flow can be demonstrated. Real status changes
  /// come from the backend (admin panel) via push notification / refresh.
  void _simulateReview(String id) {
    final userId = _session.userId;
    Timer(const Duration(seconds: 12), () {
      final list = _byUser[userId];
      if (list == null) return;
      final i = list.indexWhere((e) => e.id == id);
      if (i < 0) return;
      list[i] = list[i].copyWith(status: ReportStatus.underReview, updatedAt: DateTime.now());
      _events.emit(AppEvent.reports);
      if (_session.userId == userId) {
        _notifications.push(
          title: 'Report update',
          message: 'Your report ${list[i].reference} is now under review (demo simulation).',
          type: NotificationType.reportUpdate,
          relatedEntityId: id,
        );
      }
    });
  }
}

class ApiReportRepository implements ReportRepository {
  ApiReportRepository(this._api, this._events);
  final ApiClient _api;
  final AppEvents _events;

  @override
  Future<List<WasteReport>> getMyReports() async {
    final json = await _api.get(ApiRoutes.myReports) as List<dynamic>;
    return json.map((e) => WasteReport.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<WasteReport> submit(NewReport r) async {
    final json = await _api.postMultipart(
      ApiRoutes.reports,
      fields: {
        'category': r.category.apiValue,
        'description': r.description,
        'locationDescription': r.locationDescription,
        if (r.latitude != null) 'latitude': r.latitude,
        if (r.longitude != null) 'longitude': r.longitude,
      },
      filePath: r.imagePath.isEmpty ? null : r.imagePath,
    ) as Map<String, dynamic>;
    // Refresh My Reports, and show the "Report received" notification straight away.
    _events.emit(AppEvent.reports);
    _events.emit(AppEvent.notifications);
    return WasteReport.fromJson(json);
  }
}
