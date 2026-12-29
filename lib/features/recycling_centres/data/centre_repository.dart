import '../../../core/config/api_routes.dart';
import '../../../core/config/app_config.dart';
import '../../../core/mock/mock_data.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/cache_database.dart';
import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import 'centre_models.dart';

abstract class CentreRepository {
  Future<DataResult<List<RecyclingCentre>>> getCentres();
}

class MockCentreRepository implements CentreRepository {
  MockCentreRepository(this._network);
  final NetworkInfo _network;

  @override
  Future<DataResult<List<RecyclingCentre>>> getCentres() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!_network.isOnline) throw const OfflineException();
    return DataResult(MockData.centres);
  }
}

class ApiCentreRepository implements CentreRepository {
  ApiCentreRepository(this._api);
  final ApiClient _api;

  @override
  Future<DataResult<List<RecyclingCentre>>> getCentres() async {
    final json = await _api.get(ApiRoutes.centres) as List<dynamic>;
    return DataResult(json.map((e) => RecyclingCentre.fromJson(e as Map<String, dynamic>)).toList());
  }
}

class CachedCentreRepository implements CentreRepository {
  CachedCentreRepository({required this.remote, required this.cache});
  final CentreRepository remote;
  final CacheDatabase cache;

  static const _key = 'recycling_centres';

  /// Demo centres are not real places, so they are hidden unless asked for.
  static List<RecyclingCentre> _visible(List<RecyclingCentre> all) =>
      AppConfig.showSampleData ? all : all.where((c) => !c.isDemo).toList();

  @override
  Future<DataResult<List<RecyclingCentre>>> getCentres() async {
    try {
      final result = await remote.getCentres();
      await cache.put(_key, result.data.map((e) => e.toJson()).toList());
      return DataResult(_visible(result.data), syncedAt: DateTime.now());
    } on AppException {
      final entry = await cache.get(_key);
      if (entry == null) rethrow;
      final list = (entry.payload as List).map((e) => RecyclingCentre.fromJson(e as Map<String, dynamic>)).toList();
      return DataResult(_visible(list), fromCache: true, syncedAt: entry.updatedAt);
    }
  }
}
