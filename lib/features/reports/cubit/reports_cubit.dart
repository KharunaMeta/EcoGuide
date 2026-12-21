import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_events.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/report_models.dart';
import '../data/report_repository.dart';

class ReportsState extends Equatable {
  const ReportsState({
    this.status = ViewStatus.initial,
    this.reports = const [],
    this.filter,
    this.isSubmitting = false,
    this.errorMessage,
    this.submitError,
  });

  final ViewStatus status;
  final List<WasteReport> reports;

  /// null = all statuses.
  final ReportStatus? filter;
  final bool isSubmitting;
  final String? errorMessage;
  final String? submitError;

  List<WasteReport> get filtered =>
      filter == null ? reports : reports.where((r) => r.status == filter).toList();

  WasteReport? byId(String id) {
    for (final r in reports) {
      if (r.id == id) return r;
    }
    return null;
  }

  ReportsState copyWith({
    ViewStatus? status,
    List<WasteReport>? reports,
    ReportStatus? filter,
    bool clearFilter = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? submitError,
    bool clearSubmitError = false,
  }) =>
      ReportsState(
        status: status ?? this.status,
        reports: reports ?? this.reports,
        filter: clearFilter ? null : (filter ?? this.filter),
        isSubmitting: isSubmitting ?? this.isSubmitting,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      );

  @override
  List<Object?> get props => [status, reports, filter, isSubmitting, errorMessage, submitError];
}

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(this._repo, AppEvents events) : super(const ReportsState()) {
    _sub = events.stream.where((e) => e == AppEvent.reports).listen((_) => load(silent: true));
  }

  final ReportRepository _repo;
  late final StreamSubscription<AppEvent> _sub;

  Future<void> load({bool silent = false}) async {
    if (!silent && state.reports.isEmpty) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final reports = await _repo.getMyReports();
      emit(state.copyWith(
        status: reports.isEmpty ? ViewStatus.empty : ViewStatus.success,
        reports: reports,
        clearError: true,
      ));
    } on AppException catch (e) {
      if (!silent || state.reports.isEmpty) emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: 'We could not load your reports.'));
    }
  }

  void setFilter(ReportStatus? status) =>
      emit(status == null ? state.copyWith(clearFilter: true) : state.copyWith(filter: status));

  /// Returns the created report, or null on failure ([ReportsState.submitError] is set).
  Future<WasteReport?> submit(NewReport report) async {
    emit(state.copyWith(isSubmitting: true, clearSubmitError: true));
    try {
      final created = await _repo.submit(report);
      emit(state.copyWith(isSubmitting: false));
      return created;
    } on AppException catch (e) {
      emit(state.copyWith(isSubmitting: false, submitError: e.message));
    } catch (_) {
      emit(state.copyWith(
        isSubmitting: false,
        submitError: 'We could not submit your report. Your details are kept — please try again.',
      ));
    }
    return null;
  }

  void clearSubmitError() => emit(state.copyWith(clearSubmitError: true));

  void reset() => emit(const ReportsState());

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
