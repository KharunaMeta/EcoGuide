import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/permissions/permission_service.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../history/data/history_models.dart';
import '../../history/data/history_repository.dart';
import '../../waste_guide/data/waste_models.dart';
import '../data/scan_models.dart';
import '../data/scanner_repository.dart';

enum ScanStatus { idle, previewReady, processing, result, unidentified, error }

class ScannerState extends Equatable {
  const ScannerState({
    this.status = ScanStatus.idle,
    this.imagePath,
    this.validationMessage,
    this.result,
    this.errorMessage,
    this.permissionMessage,
    this.permissionPermanent = false,
  });

  final ScanStatus status;
  final String? imagePath;

  /// Why the chosen image can't be used (size/type). Identify is disabled while set.
  final String? validationMessage;
  final ScanResult? result;
  final String? errorMessage;

  /// Set when camera/gallery access failed; the scanner screen explains it.
  final String? permissionMessage;
  final bool permissionPermanent;

  bool get imageIsValid => imagePath != null && validationMessage == null;

  ScannerState copyWith({
    ScanStatus? status,
    String? imagePath,
    String? validationMessage,
    ScanResult? result,
    String? errorMessage,
    String? permissionMessage,
    bool? permissionPermanent,
    bool clearValidation = false,
    bool clearResult = false,
    bool clearError = false,
    bool clearPermission = false,
  }) =>
      ScannerState(
        status: status ?? this.status,
        imagePath: imagePath ?? this.imagePath,
        validationMessage: clearValidation ? null : (validationMessage ?? this.validationMessage),
        result: clearResult ? null : (result ?? this.result),
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        permissionMessage: clearPermission ? null : (permissionMessage ?? this.permissionMessage),
        permissionPermanent: permissionPermanent ?? this.permissionPermanent,
      );

  @override
  List<Object?> get props =>
      [status, imagePath, validationMessage, result, errorMessage, permissionMessage, permissionPermanent];
}

class ScannerCubit extends Cubit<ScannerState> {
  ScannerCubit(this._repo, this._images, this._history, this._permissions) : super(const ScannerState());

  final ScannerRepository _repo;
  final ImageService _images;
  final HistoryRepository _history;
  final PermissionService _permissions;

  int _runId = 0;

  /// Opens the camera or gallery. Returns true when an image was chosen.
  Future<bool> pick({required bool camera}) async {
    emit(state.copyWith(clearPermission: true));
    try {
      final path = camera ? await _images.capture() : await _images.pickFromGallery();
      if (path == null) return false;
      setImage(path);
      return true;
    } on PermissionDeniedException catch (e) {
      emit(state.copyWith(permissionMessage: e.message, permissionPermanent: e.permanent));
    } on AppException catch (e) {
      emit(state.copyWith(permissionMessage: e.message, permissionPermanent: false));
    }
    return false;
  }

  void setImage(String path) {
    final problem = ImageService.validate(path);
    emit(ScannerState(
      status: ScanStatus.previewReady,
      imagePath: path,
      validationMessage: problem,
    ));
  }

  Future<void> openAppSettings() => _permissions.openSettings();

  Future<void> identify() async {
    final path = state.imagePath;
    if (path == null || !state.imageIsValid) return;
    final run = ++_runId;
    emit(state.copyWith(status: ScanStatus.processing, clearError: true, clearResult: true));
    try {
      final result = await _repo.identify(path);
      if (run != _runId) return; // cancelled
      if (result == null) {
        emit(state.copyWith(status: ScanStatus.unidentified));
        return;
      }
      emit(state.copyWith(status: ScanStatus.result, result: result));
      final matched = result.matchedWasteItemId;
      if (matched != null) await _history.log(matched, ActivityType.scanned);
    } on AppException catch (e) {
      if (run != _runId) return;
      emit(state.copyWith(status: ScanStatus.error, errorMessage: e.message));
    } catch (_) {
      if (run != _runId) return;
      emit(state.copyWith(status: ScanStatus.error, errorMessage: const AiUnavailableException().message));
    }
  }

  void cancel() {
    _runId++;
    emit(state.copyWith(status: ScanStatus.previewReady, clearError: true));
  }

  void confirm() {
    final r = state.result;
    if (r == null) return;
    _answer(r.copyWith(confirmationStatus: ConfirmationStatus.confirmed));
  }

  /// Shows the answer straight away and saves it in the background. If saving
  /// fails the user still gets their disposal steps, so the error is ignored.
  Future<void> _answer(ScanResult answered) async {
    emit(state.copyWith(result: answered));
    try {
      await _repo.saveAnswer(answered);
    } catch (_) {}
  }

  /// User picked the correct item from the waste guide.
  void correct(WasteItem item, String categoryName) {
    final r = state.result;
    if (r == null) return;
    _answer(r.copyWith(
      suggestedItem: item.name,
      suggestedCategory: categoryName,
      matchedWasteItemId: item.id,
      confirmationStatus: ConfirmationStatus.corrected,
    ));
  }

  void reset() => emit(const ScannerState());
}
