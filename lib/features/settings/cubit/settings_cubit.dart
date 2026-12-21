import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/network_info.dart';
import '../../../core/storage/cache_database.dart';
import '../../../core/storage/prefs_store.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.collectionReminders = true,
    this.reportUpdates = true,
    this.announcements = true,
    this.simulateOffline = false,
    this.cacheEntries = 0,
    this.lastSync,
  });

  final bool collectionReminders;
  final bool reportUpdates;
  final bool announcements;
  final bool simulateOffline;
  final int cacheEntries;
  final DateTime? lastSync;

  SettingsState copyWith({
    bool? collectionReminders,
    bool? reportUpdates,
    bool? announcements,
    bool? simulateOffline,
    int? cacheEntries,
    DateTime? lastSync,
    bool clearLastSync = false,
  }) =>
      SettingsState(
        collectionReminders: collectionReminders ?? this.collectionReminders,
        reportUpdates: reportUpdates ?? this.reportUpdates,
        announcements: announcements ?? this.announcements,
        simulateOffline: simulateOffline ?? this.simulateOffline,
        cacheEntries: cacheEntries ?? this.cacheEntries,
        lastSync: clearLastSync ? null : (lastSync ?? this.lastSync),
      );

  @override
  List<Object?> get props =>
      [collectionReminders, reportUpdates, announcements, simulateOffline, cacheEntries, lastSync];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs, this._cache, this._network) : super(const SettingsState());

  final PrefsStore _prefs;
  final CacheDatabase _cache;
  final NetworkInfo _network;

  Future<void> load() async {
    emit(SettingsState(
      collectionReminders: _prefs.flag(PrefsStore.prefCollectionReminders),
      reportUpdates: _prefs.flag(PrefsStore.prefReportUpdates),
      announcements: _prefs.flag(PrefsStore.prefAnnouncements),
      simulateOffline: _network.isSimulatedOffline,
      cacheEntries: await _cache.entryCount(),
      lastSync: await _cache.lastSync(),
    ));
  }

  Future<void> refreshCacheInfo() async {
    emit(state.copyWith(
      cacheEntries: await _cache.entryCount(),
      lastSync: await _cache.lastSync(),
    ));
  }

  Future<void> setCollectionReminders(bool v) async {
    emit(state.copyWith(collectionReminders: v));
    await _prefs.setFlag(PrefsStore.prefCollectionReminders, v);
  }

  Future<void> setReportUpdates(bool v) async {
    emit(state.copyWith(reportUpdates: v));
    await _prefs.setFlag(PrefsStore.prefReportUpdates, v);
  }

  Future<void> setAnnouncements(bool v) async {
    emit(state.copyWith(announcements: v));
    await _prefs.setFlag(PrefsStore.prefAnnouncements, v);
  }

  void setSimulateOffline(bool v) {
    _network.setSimulatedOffline(v);
    emit(state.copyWith(simulateOffline: v));
  }

  Future<void> clearCache() async {
    await _cache.clear();
    emit(state.copyWith(cacheEntries: 0, clearLastSync: true));
  }
}
