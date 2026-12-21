import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config.dart';
import '../../../core/permissions/permission_service.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/geo.dart';
import '../data/centre_models.dart';
import '../data/centre_repository.dart';

enum CentreViewMode { map, list }

class CentresState extends Equatable {
  const CentresState({
    this.status = ViewStatus.initial,
    this.centres = const [],
    this.query = '',
    this.categoryFilter,
    this.viewMode = CentreViewMode.map,
    this.selectedId,
    this.refLat = AppConfig.referenceLat,
    this.refLng = AppConfig.referenceLng,
    this.hasUserLocation = false,
    this.isLocating = false,
    this.errorMessage,
    this.fromCache = false,
    this.syncedAt,
  });

  final ViewStatus status;
  final List<RecyclingCentre> centres;
  final String query;

  /// Waste category id the centre must accept (null = all).
  final String? categoryFilter;
  final CentreViewMode viewMode;
  final String? selectedId;

  /// Reference point for distances: the user if inside the demo area, otherwise Sibu centre.
  final double refLat;
  final double refLng;
  final bool hasUserLocation;
  final bool isLocating;
  final String? errorMessage;
  final bool fromCache;
  final DateTime? syncedAt;

  String get referenceLabel => hasUserLocation ? 'your location' : 'Sibu town centre (demo reference)';

  List<CentreEntry> get visible {
    final q = query.trim().toLowerCase();
    final entries = centres.where((c) {
      if (categoryFilter != null && !c.accepts(categoryFilter!)) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) || c.address.toLowerCase().contains(q);
    }).map((c) => CentreEntry(c, Geo.distanceKm(refLat, refLng, c.latitude, c.longitude))).toList();
    entries.sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));
    return entries;
  }

  CentreEntry? entryById(String id) {
    for (final c in centres) {
      if (c.id == id) return CentreEntry(c, Geo.distanceKm(refLat, refLng, c.latitude, c.longitude));
    }
    return null;
  }

  /// Centres (nearest first) that accept a given waste category.
  List<CentreEntry> acceptingCategory(String categoryId) =>
      centres.where((c) => c.accepts(categoryId)).map((c) {
        return CentreEntry(c, Geo.distanceKm(refLat, refLng, c.latitude, c.longitude));
      }).toList()
        ..sort((a, b) => (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0));

  CentresState copyWith({
    ViewStatus? status,
    List<RecyclingCentre>? centres,
    String? query,
    String? categoryFilter,
    bool clearCategory = false,
    CentreViewMode? viewMode,
    String? selectedId,
    bool clearSelected = false,
    double? refLat,
    double? refLng,
    bool? hasUserLocation,
    bool? isLocating,
    String? errorMessage,
    bool clearError = false,
    bool? fromCache,
    DateTime? syncedAt,
  }) =>
      CentresState(
        status: status ?? this.status,
        centres: centres ?? this.centres,
        query: query ?? this.query,
        categoryFilter: clearCategory ? null : (categoryFilter ?? this.categoryFilter),
        viewMode: viewMode ?? this.viewMode,
        selectedId: clearSelected ? null : (selectedId ?? this.selectedId),
        refLat: refLat ?? this.refLat,
        refLng: refLng ?? this.refLng,
        hasUserLocation: hasUserLocation ?? this.hasUserLocation,
        isLocating: isLocating ?? this.isLocating,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        fromCache: fromCache ?? this.fromCache,
        syncedAt: syncedAt ?? this.syncedAt,
      );

  @override
  List<Object?> get props => [
        status,
        centres,
        query,
        categoryFilter,
        viewMode,
        selectedId,
        refLat,
        refLng,
        hasUserLocation,
        isLocating,
        errorMessage,
        fromCache,
        syncedAt,
      ];
}

class CentresCubit extends Cubit<CentresState> {
  CentresCubit(this._repo, this._location) : super(const CentresState());

  final CentreRepository _repo;
  final LocationService _location;

  Future<void> load() async {
    if (state.centres.isEmpty) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final result = await _repo.getCentres();
      emit(state.copyWith(
        status: result.data.isEmpty ? ViewStatus.empty : ViewStatus.success,
        centres: result.data,
        fromCache: result.fromCache,
        syncedAt: result.syncedAt,
        clearError: true,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: 'We could not load recycling centres.'));
    }
  }

  void setQuery(String q) => emit(state.copyWith(query: q));
  void setCategoryFilter(String? id) =>
      emit(id == null ? state.copyWith(clearCategory: true) : state.copyWith(categoryFilter: id));
  void setViewMode(CentreViewMode mode) => emit(state.copyWith(viewMode: mode));
  void select(String? id) =>
      emit(id == null ? state.copyWith(clearSelected: true) : state.copyWith(selectedId: id));

  /// Requests GPS. Returns the result so the screen can show an explanation.
  Future<LocationResult> locate() async {
    emit(state.copyWith(isLocating: true));
    final result = await _location.currentPosition();
    if (result.isSuccess) {
      final lat = result.latitude!;
      final lng = result.longitude!;
      final nearDemoArea =
          Geo.distanceKm(lat, lng, AppConfig.referenceLat, AppConfig.referenceLng) <= AppConfig.demoAreaRadiusKm;
      emit(state.copyWith(
        isLocating: false,
        refLat: nearDemoArea ? lat : AppConfig.referenceLat,
        refLng: nearDemoArea ? lng : AppConfig.referenceLng,
        hasUserLocation: nearDemoArea,
      ));
    } else {
      emit(state.copyWith(isLocating: false));
    }
    return result;
  }

  /// True if the last successful GPS fix was outside the area covered by the demo data.
  Future<void> openLocationSettings(LocationFailure failure) => failure == LocationFailure.serviceDisabled
      ? _location.openLocationSettings()
      : _location.openSettings();
}
