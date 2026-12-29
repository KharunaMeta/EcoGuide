import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/app_exceptions.dart';
import '../../../core/utils/data_result.dart';
import '../data/campaign_models.dart';
import '../data/campaign_repository.dart';

class CampaignsState extends Equatable {
  const CampaignsState({
    this.status = ViewStatus.initial,
    this.campaigns = const [],
    this.asOf,
    this.fromCache = false,
    this.errorMessage,
  });

  final ViewStatus status;
  final List<RecyclingCampaign> campaigns;

  /// Time of the last refresh. Part of the state so that "Coming soon" turns
  /// into "Happening now" on screen even when the list itself is unchanged.
  final DateTime? asOf;
  final bool fromCache;
  final String? errorMessage;

  /// Happening now first, then upcoming by start date. Ended ones are left out
  /// (a saved offline list can still contain them). An event that repeats at the
  /// same place shows only its next date, so its pins do not pile up.
  List<RecyclingCampaign> get active {
    final now = asOf ?? DateTime.now();
    final sorted = campaigns.where((c) => c.phaseAt(now) != CampaignPhase.ended).toList()
      ..sort((a, b) {
        final byPhase = a.phaseAt(now).index.compareTo(b.phaseAt(now).index);
        return byPhase != 0 ? byPhase : a.startsAt.compareTo(b.startsAt);
      });
    final seen = <(String, double, double)>{};
    return sorted.where((c) => seen.add((c.title, c.latitude, c.longitude))).toList();
  }

  CampaignPhase phaseOf(RecyclingCampaign c) => c.phaseAt(asOf ?? DateTime.now());

  RecyclingCampaign? byId(String id) {
    for (final c in campaigns) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  List<Object?> get props => [status, campaigns, asOf, fromCache, errorMessage];
}

class CampaignsCubit extends Cubit<CampaignsState> {
  CampaignsCubit(this._repo) : super(const CampaignsState());

  final CampaignRepository _repo;

  Future<void> load() async {
    final previous = state;
    if (previous.campaigns.isEmpty && previous.status != ViewStatus.empty) {
      emit(const CampaignsState(status: ViewStatus.loading));
    }
    try {
      final result = await _repo.getCampaigns();
      if (isClosed) return;
      emit(CampaignsState(
        status: result.data.isEmpty ? ViewStatus.empty : ViewStatus.success,
        campaigns: result.data,
        asOf: DateTime.now(),
        fromCache: result.fromCache,
      ));
    } catch (e) {
      if (isClosed) return;
      // Keep showing what we have if a background refresh fails.
      if (previous.campaigns.isNotEmpty) {
        emit(CampaignsState(status: ViewStatus.success, campaigns: previous.campaigns, asOf: DateTime.now(), fromCache: true));
      } else {
        emit(CampaignsState(
          status: ViewStatus.error,
          errorMessage: e is AppException ? e.message : 'We could not load recycling campaigns.',
        ));
      }
    }
  }
}
