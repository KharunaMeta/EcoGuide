import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/prefs_store.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/waste_models.dart';
import '../data/waste_repository.dart';

class WasteGuideState extends Equatable {
  const WasteGuideState({
    this.status = ViewStatus.initial,
    this.categories = const [],
    this.items = const [],
    this.query = '',
    this.selectedCategoryId,
    this.recentSearches = const [],
    this.errorMessage,
    this.fromCache = false,
    this.syncedAt,
    this.focusRequest = 0,
  });

  final ViewStatus status;
  final List<WasteCategory> categories;
  final List<WasteItem> items;
  final String query;
  final String? selectedCategoryId;
  final List<String> recentSearches;
  final String? errorMessage;
  final bool fromCache;
  final DateTime? syncedAt;

  /// Incremented to ask the Guide screen to focus its search field.
  final int focusRequest;

  bool get isFiltering => query.trim().isNotEmpty || selectedCategoryId != null;

  List<WasteItem> get filteredItems {
    final q = query.trim().toLowerCase();
    return items.where((item) {
      if (selectedCategoryId != null && item.categoryId != selectedCategoryId) return false;
      if (q.isEmpty) return true;
      final categoryName = categoryById(item.categoryId)?.name.toLowerCase() ?? '';
      return item.name.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          categoryName.contains(q);
    }).toList();
  }

  /// First few items shown as "Popular" when nothing is being searched.
  List<WasteItem> get popularItems => items.take(6).toList();

  WasteCategory? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  WasteItem? itemById(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  WasteGuideState copyWith({
    ViewStatus? status,
    List<WasteCategory>? categories,
    List<WasteItem>? items,
    String? query,
    String? selectedCategoryId,
    bool clearCategory = false,
    List<String>? recentSearches,
    String? errorMessage,
    bool clearError = false,
    bool? fromCache,
    DateTime? syncedAt,
    int? focusRequest,
  }) =>
      WasteGuideState(
        status: status ?? this.status,
        categories: categories ?? this.categories,
        items: items ?? this.items,
        query: query ?? this.query,
        selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
        recentSearches: recentSearches ?? this.recentSearches,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        fromCache: fromCache ?? this.fromCache,
        syncedAt: syncedAt ?? this.syncedAt,
        focusRequest: focusRequest ?? this.focusRequest,
      );

  @override
  List<Object?> get props => [
        status,
        categories,
        items,
        query,
        selectedCategoryId,
        recentSearches,
        errorMessage,
        fromCache,
        syncedAt,
        focusRequest,
      ];
}

class WasteGuideCubit extends Cubit<WasteGuideState> {
  WasteGuideCubit(this._repo, this._prefs) : super(const WasteGuideState());

  final WasteGuideRepository _repo;
  final PrefsStore _prefs;

  Future<void> load() async {
    if (state.items.isEmpty) emit(state.copyWith(status: ViewStatus.loading, clearError: true));
    try {
      final categories = await _repo.getCategories();
      final items = await _repo.getItems();
      emit(state.copyWith(
        status: items.data.isEmpty ? ViewStatus.empty : ViewStatus.success,
        categories: categories.data,
        items: items.data,
        fromCache: items.fromCache || categories.fromCache,
        syncedAt: items.syncedAt,
        recentSearches: _prefs.recentSearches,
        clearError: true,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(status: ViewStatus.error, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: ViewStatus.error,
        errorMessage: 'We could not load the waste guide. Please try again.',
      ));
    }
  }

  void setQuery(String query) => emit(state.copyWith(query: query));

  void selectCategory(String? id) => emit(id == null
      ? state.copyWith(clearCategory: true)
      : state.copyWith(selectedCategoryId: id));

  void clearFilters() => emit(state.copyWith(query: '', clearCategory: true));

  void requestSearchFocus() => emit(state.copyWith(focusRequest: state.focusRequest + 1));

  Future<void> rememberSearch(String query) async {
    final q = query.trim();
    if (q.length < 2) return;
    final recents = [q, ...state.recentSearches.where((r) => r.toLowerCase() != q.toLowerCase())].take(6).toList();
    emit(state.copyWith(recentSearches: recents));
    await _prefs.setRecentSearches(recents);
  }

  Future<void> clearRecentSearches() async {
    emit(state.copyWith(recentSearches: const []));
    await _prefs.setRecentSearches(const []);
  }
}
