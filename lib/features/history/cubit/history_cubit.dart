import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_events.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/history_models.dart';
import '../data/history_repository.dart';

class HistoryState extends Equatable {
  const HistoryState({
    this.status = ViewStatus.initial,
    this.activities = const [],
    this.filter,
    this.errorMessage,
  });

  final ViewStatus status;
  final List<RecyclingActivity> activities;

  /// null = show everything.
  final ActivityType? filter;
  final String? errorMessage;

  List<RecyclingActivity> get filtered =>
      filter == null ? activities : activities.where((a) => a.activityType == filter).toList();

  HistoryState copyWith({
    ViewStatus? status,
    List<RecyclingActivity>? activities,
    ActivityType? filter,
    bool clearFilter = false,
    String? errorMessage,
    bool clearError = false,
  }) =>
      HistoryState(
        status: status ?? this.status,
        activities: activities ?? this.activities,
        filter: clearFilter ? null : (filter ?? this.filter),
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, activities, filter, errorMessage];
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repo, AppEvents events) : super(const HistoryState()) {
    _sub = events.stream.where((e) => e == AppEvent.history).listen((_) => load(silent: true));
  }

  final HistoryRepository _repo;
  late final StreamSubscription<AppEvent> _sub;

  Future<void> load({bool silent = false}) async {
    if (!silent && state.activities.isEmpty) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final list = await _repo.getActivities();
      emit(state.copyWith(
        status: list.isEmpty ? ViewStatus.empty : ViewStatus.success,
        activities: list,
        clearError: true,
      ));
    } on AppException catch (e) {
      if (!silent || state.activities.isEmpty) emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: 'We could not load your activity.'));
    }
  }

  void setFilter(ActivityType? type) =>
      emit(type == null ? state.copyWith(clearFilter: true) : state.copyWith(filter: type));

  /// User explicitly confirms they recycled/disposed of an item.
  Future<void> confirmRecycling(String wasteItemId) => _repo.log(wasteItemId, ActivityType.confirmedRecycling);

  void reset() => emit(const HistoryState());

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
