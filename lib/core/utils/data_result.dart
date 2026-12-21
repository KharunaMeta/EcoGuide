/// Wraps repository data with cache metadata so the UI can show offline hints.
class DataResult<T> {
  const DataResult(this.data, {this.fromCache = false, this.syncedAt});

  final T data;
  final bool fromCache;
  final DateTime? syncedAt;
}

/// Shared load status used by every Cubit state.
enum ViewStatus { initial, loading, success, empty, error }
