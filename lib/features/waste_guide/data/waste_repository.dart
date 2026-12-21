import '../../../core/config/api_routes.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/cache_database.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import 'waste_models.dart';

abstract class WasteGuideRepository {
  Future<DataResult<List<WasteCategory>>> getCategories();
  Future<DataResult<List<WasteItem>>> getItems();
}

class MockWasteGuideRepository implements WasteGuideRepository {
  MockWasteGuideRepository(this._network);
  final NetworkInfo _network;

  Future<void> _gate() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!_network.isOnline) throw const OfflineException();
  }

  @override
  Future<DataResult<List<WasteCategory>>> getCategories() async {
    await _gate();
    return const DataResult(MockData.categories);
  }

  @override
  Future<DataResult<List<WasteItem>>> getItems() async {
    await _gate();
    return DataResult(MockData.wasteItems);
  }
}

class ApiWasteGuideRepository implements WasteGuideRepository {
  ApiWasteGuideRepository(this._api);
  final ApiClient _api;

  @override
  Future<DataResult<List<WasteCategory>>> getCategories() async {
    final json = await _api.get(ApiRoutes.categories) as List<dynamic>;
    return DataResult(json.map((e) => WasteCategory.fromJson(e as Map<String, dynamic>)).toList());
  }

  @override
  Future<DataResult<List<WasteItem>>> getItems() async {
    final json = await _api.get(ApiRoutes.wasteItems) as List<dynamic>;
    return DataResult(json.map((e) => WasteItem.fromJson(e as Map<String, dynamic>)).toList());
  }
}

/// Offline-first decorator: tries [remote], stores the result in SQLite, and
/// falls back to the cache when the network/backend is unavailable.
class CachedWasteGuideRepository implements WasteGuideRepository {
  CachedWasteGuideRepository({required this.remote, required this.cache});

  final WasteGuideRepository remote;
  final CacheDatabase cache;

  static const _categoriesKey = 'waste_categories';
  static const _itemsKey = 'waste_items';

  @override
  Future<DataResult<List<WasteCategory>>> getCategories() async {
    try {
      final result = await remote.getCategories();
      await cache.put(_categoriesKey, result.data.map((e) => e.toJson()).toList());
      return DataResult(result.data, syncedAt: DateTime.now());
    } on AppException {
      final entry = await cache.get(_categoriesKey);
      if (entry == null) rethrow;
      final list = (entry.payload as List).map((e) => WasteCategory.fromJson(e as Map<String, dynamic>)).toList();
      return DataResult(list, fromCache: true, syncedAt: entry.updatedAt);
    }
  }

  @override
  Future<DataResult<List<WasteItem>>> getItems() async {
    try {
      final result = await remote.getItems();
      await cache.put(_itemsKey, result.data.map((e) => e.toJson()).toList());
      return DataResult(result.data, syncedAt: DateTime.now());
    } on AppException {
      final entry = await cache.get(_itemsKey);
      if (entry == null) rethrow;
      final list = (entry.payload as List).map((e) => WasteItem.fromJson(e as Map<String, dynamic>)).toList();
      return DataResult(list, fromCache: true, syncedAt: entry.updatedAt);
    }
  }
}
