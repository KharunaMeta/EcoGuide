import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_events.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/dashboard_models.dart';
import '../data/dashboard_repository.dart';

class DashboardState extends Equatable {
  const DashboardState({this.status = ViewStatus.initial, this.data, this.errorMessage});

  final ViewStatus status;
  final DashboardData? data;
  final String? errorMessage;

  DashboardState copyWith({ViewStatus? status, DashboardData? data, String? errorMessage, bool clearError = false}) =>
      DashboardState(
        status: status ?? this.status,
        data: data ?? this.data,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, data, errorMessage];
}

/// Reactive dashboard: refreshes whenever reports, history or reminders change.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repo, AppEvents events) : super(const DashboardState()) {
    _sub = events.stream.listen((_) => load(silent: true));
  }

  final DashboardRepository _repo;
  late final StreamSubscription<AppEvent> _sub;

  Future<void> load({bool silent = false}) async {
    if (!silent && state.data == null) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final data = await _repo.getDashboard();
      emit(DashboardState(status: ViewStatus.success, data: data));
    } on AppException catch (e) {
      if (!silent || state.data == null) emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: 'We could not load your dashboard.'));
    }
  }

  void reset() => emit(const DashboardState());

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
