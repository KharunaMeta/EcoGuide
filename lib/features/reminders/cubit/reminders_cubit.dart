import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_events.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/reminder_models.dart';
import '../data/reminder_repository.dart';

class RemindersState extends Equatable {
  const RemindersState({
    this.status = ViewStatus.initial,
    this.reminders = const [],
    this.errorMessage,
  });

  final ViewStatus status;
  final List<CollectionReminder> reminders;
  final String? errorMessage;

  List<CollectionReminder> get upcoming {
    final now = DateTime.now();
    return reminders.where((r) => r.scheduledDateTime.isAfter(now)).toList();
  }

  RemindersState copyWith({ViewStatus? status, List<CollectionReminder>? reminders, String? errorMessage, bool clearError = false}) =>
      RemindersState(
        status: status ?? this.status,
        reminders: reminders ?? this.reminders,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, reminders, errorMessage];
}

class RemindersCubit extends Cubit<RemindersState> {
  RemindersCubit(this._repo, AppEvents events) : super(const RemindersState()) {
    _sub = events.stream.where((e) => e == AppEvent.reminders).listen((_) => load(silent: true));
  }

  final ReminderRepository _repo;
  late final StreamSubscription<AppEvent> _sub;

  Future<void> load({bool silent = false}) async {
    if (!silent && state.reminders.isEmpty) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final list = await _repo.getReminders();
      emit(state.copyWith(
        status: list.isEmpty ? ViewStatus.empty : ViewStatus.success,
        reminders: list,
        clearError: true,
      ));
    } on AppException catch (e) {
      if (!silent || state.reminders.isEmpty) emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: 'We could not load reminders.'));
    }
  }

  Future<void> setEnabled(String id, bool enabled) async {
    emit(state.copyWith(reminders: [
      for (final r in state.reminders) r.id == id ? r.copyWith(isEnabled: enabled) : r,
    ]));
    await _repo.setEnabled(id, enabled);
  }

  Future<void> addPersonal(String title, DateTime when) async {
    await _repo.addPersonal(title: title, when: when);
  }

  Future<void> remove(String id) => _repo.remove(id);

  void reset() => emit(const RemindersState());

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
