import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_events.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/notification_models.dart';
import '../data/notification_repository.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = ViewStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final ViewStatus status;
  final List<AppNotification> items;
  final String? errorMessage;

  int get unreadCount => items.where((n) => !n.isRead).length;

  NotificationsState copyWith({ViewStatus? status, List<AppNotification>? items, String? errorMessage, bool clearError = false}) =>
      NotificationsState(
        status: status ?? this.status,
        items: items ?? this.items,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, items, errorMessage];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repo, AppEvents events) : super(const NotificationsState()) {
    _sub = events.stream.where((e) => e == AppEvent.notifications).listen((_) => load(silent: true));
  }

  final NotificationRepository _repo;
  late final StreamSubscription<AppEvent> _sub;

  Future<void> load({bool silent = false}) async {
    if (!silent && state.items.isEmpty) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final items = await _repo.getNotifications();
      emit(state.copyWith(
        status: items.isEmpty ? ViewStatus.empty : ViewStatus.success,
        items: items,
        clearError: true,
      ));
    } on AppException catch (e) {
      if (!silent || state.items.isEmpty) emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: 'We could not load notifications.'));
    }
  }

  Future<void> markRead(String id) async {
    // Optimistic update so the dot disappears immediately.
    emit(state.copyWith(items: [
      for (final n in state.items) n.id == id ? n.copyWith(isRead: true) : n,
    ]));
    try {
      await _repo.markRead(id);
    } catch (_) {
      await load(silent: true);
    }
  }

  Future<void> markAllRead() async {
    emit(state.copyWith(items: [for (final n in state.items) n.copyWith(isRead: true)]));
    try {
      await _repo.markAllRead();
    } catch (_) {
      await load(silent: true);
    }
  }

  void reset() => emit(const NotificationsState());

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
