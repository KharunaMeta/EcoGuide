import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_exceptions.dart';
import '../data/auth_repository.dart';
import '../data/user_model.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isBusy = false,
    this.errorMessage,
    this.notice,
  });

  final AuthStatus status;
  final User? user;

  /// A login / register / profile request is in flight.
  final bool isBusy;
  final String? errorMessage;

  /// Informational message shown on the login screen (e.g. session expired).
  final String? notice;

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    bool? isBusy,
    String? errorMessage,
    String? notice,
    bool clearError = false,
    bool clearNotice = false,
    bool clearUser = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        isBusy: isBusy ?? this.isBusy,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        notice: clearNotice ? null : (notice ?? this.notice),
      );

  @override
  List<Object?> get props => [status, user, isBusy, errorMessage, notice];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthState());

  final AuthRepository _repo;

  Future<void> restoreSession() async {
    try {
      final user = await _repo.restoreSession();
      emit(user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user));
    } catch (_) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<bool> login(String email, String password) async {
    emit(state.copyWith(isBusy: true, clearError: true, clearNotice: true));
    try {
      final user = await _repo.login(email: email, password: password);
      emit(AuthState(status: AuthStatus.authenticated, user: user));
      return true;
    } on AppException catch (e) {
      emit(state.copyWith(isBusy: false, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(isBusy: false, errorMessage: 'Something went wrong. Please try again.'));
    }
    return false;
  }

  Future<bool> register(String fullName, String email, String password) async {
    emit(state.copyWith(isBusy: true, clearError: true, clearNotice: true));
    try {
      final user = await _repo.register(fullName: fullName, email: email, password: password);
      emit(AuthState(status: AuthStatus.authenticated, user: user));
      return true;
    } on AppException catch (e) {
      emit(state.copyWith(isBusy: false, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(isBusy: false, errorMessage: 'Something went wrong. Please try again.'));
    }
    return false;
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  /// Called when the API returns 401 (token expired) or from the demo tools.
  Future<void> expireSession() async {
    if (state.status != AuthStatus.authenticated) return;
    await _repo.logout();
    emit(const AuthState(
      status: AuthStatus.unauthenticated,
      notice: 'Your session has expired. Please log in again.',
    ));
  }

  Future<bool> updateProfile({String? fullName, String? email, String? preferredLocation}) async {
    final current = state.user;
    if (current == null) return false;
    emit(state.copyWith(isBusy: true, clearError: true));
    try {
      final updated = await _repo.updateProfile(
        current,
        fullName: fullName,
        email: email,
        preferredLocation: preferredLocation,
      );
      emit(state.copyWith(isBusy: false, user: updated));
      return true;
    } on AppException catch (e) {
      emit(state.copyWith(isBusy: false, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(isBusy: false, errorMessage: 'Could not save your changes. Please try again.'));
    }
    return false;
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
