import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/permissions/permission_service.dart';
import '../../../core/theme/eco_assets.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_art.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_illustrations.dart';
import '../../../core/widgets/eco_map_view.dart';
import '../../../core/widgets/eco_search_bar.dart';
import '../../../core/widgets/eco_states.dart';
import '../../campaigns/cubit/campaigns_cubit.dart';
import '../../campaigns/data/campaign_models.dart';
import '../../campaigns/presentation/campaign_card.dart';
import '../../waste_guide/cubit/waste_guide_cubit.dart';
import '../../waste_guide/data/waste_models.dart';
import '../cubit/centres_cubit.dart';
import '../data/centre_models.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final _search = TextEditingController();
  bool _campaignsOnly = false;
  String? _selectedCampaignId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _locate(BuildContext context) async {
    final cubit = context.read<CentresCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await cubit.locate();
    if (!mounted) return;
    if (!result.isSuccess) {
      final failure = result.failure!;
      final needsSettings = failure == LocationFailure.serviceDisabled || failure == LocationFailure.deniedForever;
      EcoToast.showOn(
        messenger,
        result.message,
        isError: true,
        action: needsSettings
            ? SnackBarAction(label: 'Settings', textColor: Colors.white, onPressed: () => cubit.openLocationSettings(failure))
            : null,
      );
    } else if (!cubit.state.hasUserLocation) {
      EcoToast.showOn(
        messenger,
        'You are outside the demo area, so distances are measured from Sibu town centre.',
      );
    } else {
      EcoToast.showOn(messenger, 'Using your current location.');
    }
  }

  Future<void> _directions(BuildContext context, RecyclingCentre c) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ExternalLinks.openDirections(c.latitude, c.longitude);
    if (!ok) {
      EcoToast.showOn(messenger, 'No maps app could be opened. Check your connection or install a maps app.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CentresCubit>();
    final guide = context.watch<WasteGuideCubit>().state;
    final campaigns = context.watch<CampaignsCubit>().state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<CentresCubit, CentresState>(
          listenWhen: (a, b) => a.query != b.query && b.query != _search.text,
          listener: (_, s) => _search.text = s.query,
          builder: (context, state) {
            // Filter chips: categories that at least one centre or campaign accepts, plus the
            // one picked in the waste guide, so an active filter is always visible.
            final acceptedIds = {
              if (state.categoryFilter != null) state.categoryFilter!,
              for (final c in state.centres) ...c.acceptedCategoryIds,
              for (final c in campaigns.active) ...c.acceptedCategoryIds,
            };
            final chipCategories = guide.categories.where((c) => acceptedIds.contains(c.id)).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, EcoSpacing.m, EcoSpacing.screen, 0),
                  child: Row(
                    children: [
                      const Sprout(SproutPose.head, height: 46, semanticLabel: 'Sprout'),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Nearby centres', style: EcoText.pageTitle)),
                      _ModeToggle(
                        mode: state.viewMode,
                        onChanged: cubit.setViewMode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: EcoSpacing.screenPadding,
                  child: Row(
                    children: [
                      Expanded(
                        child: EcoSearchBar(
                          controller: _search,
                          hint: 'Search centres',
                          onChanged: cubit.setQuery,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Use my current location',
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: EcoColors.sunshine,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: EcoShadows.lip(EcoColors.sunshineDark, depth: 4),
                          ),
                          child: state.isLocating
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(strokeWidth: 3, color: EcoColors.deepForest),
                                )
                              : IconButton(
                                  tooltip: 'Use my current location',
                                  icon: Icon(state.hasUserLocation ? Icons.my_location_rounded : Icons.location_searching_rounded,
                                      color: EcoColors.deepForest),
                                  onPressed: () => _locate(context),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                EcoChipRow(children: [
                  EcoFilterChip(
                    label: 'All',
                    selected: state.categoryFilter == null && !_campaignsOnly,
                    onSelected: () {
                      setState(() => _campaignsOnly = false);
                      cubit.setCategoryFilter(null);
                    },
                  ),
                  EcoFilterChip(
                    label: 'Campaigns',
                    icon: Icons.campaign_rounded,
                    selected: _campaignsOnly,
                    onSelected: () => setState(() => _campaignsOnly = !_campaignsOnly),
                  ),
                  for (final c in chipCategories)
                    EcoFilterChip(
                      label: c.shortName,
                      selected: state.categoryFilter == c.id,
                      art: CategoryVisual.of(c).art,
                      onSelected: () => cubit.setCategoryFilter(c.id),
                    ),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 4, EcoSpacing.screen, 8),
                  child: Text(
                    'Distances from ${state.referenceLabel}.'
                    '${state.centres.any((c) => c.isDemo) || campaigns.active.any((c) => c.isDemo) ? ' Entries marked as demonstration or sample are not real.' : ''}',
                    style: EcoText.caption,
                  ),
                ),
                if (state.fromCache || campaigns.fromCache)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, 8),
                    child: const EcoOfflineBanner(message: 'Showing saved centres and campaigns. Live map data may be unavailable offline.'),
                  ),
                Expanded(
                  child: _Content(
                    state: state,
                    campaigns: campaigns,
                    campaignsOnly: _campaignsOnly,
                    selectedCampaignId: _selectedCampaignId,
                    categories: guide.categories,
                    onDirections: (c) => _directions(context, c),
                    onSelectCentre: (id) {
                      setState(() => _selectedCampaignId = null);
                      cubit.select(id);
                    },
                    onSelectCampaign: (id) {
                      setState(() => _selectedCampaignId = id);
                      cubit.select(null);
                    },
                    onClearFilters: () {
                      setState(() => _campaignsOnly = false);
                      cubit.setQuery('');
                      cubit.setCategoryFilter(null);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final CentreViewMode mode;
  final ValueChanged<CentreViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(CentreViewMode m, IconData icon, String label) {
      final selected = mode == m;
      return Semantics(
        button: true,
        selected: selected,
        label: '$label view',
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => onChanged(m),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected ? EcoColors.meadow : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: selected ? Colors.white : EcoColors.textSecondary),
                const SizedBox(width: 4),
                Text(label, style: EcoText.label.copyWith(color: selected ? Colors.white : EcoColors.textSecondary)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: EcoColors.border, width: 2),
        boxShadow: EcoShadows.lip(EcoColors.cardLip, depth: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg(CentreViewMode.map, Icons.map_rounded, 'Map'),
          seg(CentreViewMode.list, Icons.view_list_rounded, 'List'),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.state,
    required this.campaigns,
    required this.campaignsOnly,
    required this.selectedCampaignId,
    required this.categories,
    required this.onDirections,
    required this.onSelectCentre,
    required this.onSelectCampaign,
    required this.onClearFilters,
  });

  final CentresState state;
  final CampaignsState campaigns;
  final bool campaignsOnly;
  final String? selectedCampaignId;
  final List<WasteCategory> categories;
  final ValueChanged<RecyclingCentre> onDirections;
  final ValueChanged<String> onSelectCentre;
  final ValueChanged<String> onSelectCampaign;
  final VoidCallback onClearFilters;

  /// Waste guide categories that no known place in Sibu takes.
  static const _noPlaceMessages = {
    'organic': 'The places we list in Sibu do not take food or garden waste. Compost it at home if you can.',
    'hazardous':
        'We have not found a place in Sibu for household batteries, bulbs, chemicals or cooking oil. Tzu Chi centres accept car batteries.',
    'general': 'These items, such as styrofoam, are not accepted for recycling. Put them in general waste.',
  };

  /// The search box and material filter apply to campaigns too.
  List<RecyclingCampaign> get _visibleCampaigns {
    final q = state.query.trim().toLowerCase();
    return campaigns.active.where((c) {
      if (state.categoryFilter != null && !c.acceptedCategoryIds.contains(state.categoryFilter)) return false;
      return q.isEmpty || c.title.toLowerCase().contains(q) || c.locationName.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final status = campaignsOnly ? campaigns.status : state.status;
    switch (status) {
      case ViewStatus.initial:
      case ViewStatus.loading:
        return const EcoLoadingState();
      case ViewStatus.error:
        return EcoErrorState(
          title: campaignsOnly ? 'Could not load campaigns' : 'Could not load centres',
          message: (campaignsOnly ? campaigns.errorMessage : state.errorMessage) ??
              'Please check your connection and try again.',
          onRetry: () {
            context.read<CentresCubit>().load();
            context.read<CampaignsCubit>().load();
          },
        );
      case ViewStatus.empty:
      case ViewStatus.success:
        break;
    }

    final shownCampaigns = _visibleCampaigns;
    final entries = campaignsOnly ? const <CentreEntry>[] : state.visible;
    if (entries.isEmpty && shownCampaigns.isEmpty) {
      final filtered = state.query.trim().isNotEmpty || state.categoryFilter != null;
      if (campaignsOnly && !filtered) {
        return const EcoEmptyState(
          title: 'No campaigns right now',
          message: 'We will notify you when a recycling campaign in Sibu is coming up.',
          illustration: EcoIllustrationType.map,
        );
      }
      if (!filtered) {
        return const EcoEmptyState(
          title: 'No centres yet',
          message: 'Recycling centre information will appear here once it is available.',
          illustration: EcoIllustrationType.map,
        );
      }
      final noPlace = state.query.trim().isEmpty && !campaignsOnly ? _noPlaceMessages[state.categoryFilter] : null;
      if (noPlace != null) {
        return EcoEmptyState(
          title: 'No drop-off place found',
          message: noPlace,
          illustration: EcoIllustrationType.map,
          actionLabel: 'Show all places',
          onAction: onClearFilters,
        );
      }
      return EcoEmptyState(
        title: 'Nothing matches',
        message: 'No centre or campaign matches these filters. Try a different material or clear the search.',
        illustration: EcoIllustrationType.map,
        actionLabel: 'Clear filters',
        onAction: onClearFilters,
      );
    }

    if (state.viewMode == CentreViewMode.list) {
      return LayoutBuilder(builder: (context, box) {
        final hPad = ((box.maxWidth - EcoLayout.maxContentWidth) / 2).clamp(EcoSpacing.screen, 4000.0).toDouble();
        return ListView(
          padding: EdgeInsets.fromLTRB(hPad, 6, hPad, EcoSpacing.xl),
          children: _cards(context, shownCampaigns, entries),
        );
      });
    }

    // Map mode: street map + draggable bottom sheet with the same cards.
    const sheetSize = 0.34;
    return LayoutBuilder(builder: (context, box) {
      return Stack(
        children: [
          Positioned.fill(
            child: EcoMapView(
              centres: [for (final e in entries) e.centre],
              campaigns: shownCampaigns,
              refLat: state.refLat,
              refLng: state.refLng,
              selectedId: state.selectedId,
              selectedCampaignId: selectedCampaignId,
              onSelect: onSelectCentre,
              onSelectCampaign: onSelectCampaign,
              bottomInset: box.maxHeight * sheetSize,
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: sheetSize,
            minChildSize: 0.13,
            maxChildSize: 0.88,
            snap: true,
            snapSizes: const [0.13, sheetSize, 0.88],
            builder: (context, controller) => Container(
              decoration: const BoxDecoration(
                color: EcoColors.vanilla,
                borderRadius: BorderRadius.vertical(top: Radius.circular(EcoRadius.sheet)),
                border: Border(top: BorderSide(color: Colors.white, width: 3)),
                boxShadow: [BoxShadow(color: Color(0x33304528), blurRadius: 18, offset: Offset(0, -4))],
              ),
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 8, EcoSpacing.screen, EcoSpacing.xl),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(color: EcoColors.sage, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._cards(context, shownCampaigns, entries),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  /// Campaigns, then centres nearest first. A pin tapped on the map moves its
  /// card to the very top so it is visible without scrolling.
  List<Widget> _cards(BuildContext context, List<RecyclingCampaign> shownCampaigns, List<CentreEntry> entries) {
    Widget campaignCard(RecyclingCampaign c) => CampaignCard(
          campaign: c,
          phase: campaigns.phaseOf(c),
          highlighted: c.id == selectedCampaignId,
          onTap: () => context.push(Routes.campaign(c.id)),
        );
    Widget centreCard(CentreEntry e) => EcoCentreCard(
          entry: e,
          categories: categories,
          highlighted: e.centre.id == state.selectedId,
          onTap: () => context.push(Routes.centre(e.centre.id)),
          onDirections: () => onDirections(e.centre),
        );

    final onMap = state.viewMode == CentreViewMode.map;
    bool campaignSelected(RecyclingCampaign c) => onMap && c.id == selectedCampaignId;
    bool centreSelected(CentreEntry e) => onMap && e.centre.id == state.selectedId;

    final otherCampaigns = shownCampaigns.where((c) => !campaignSelected(c));
    final otherCentres = entries.where((e) => !centreSelected(e));
    final widgets = <Widget>[
      ...shownCampaigns.where(campaignSelected).map(campaignCard),
      ...entries.where(centreSelected).map(centreCard),
      if (otherCampaigns.isNotEmpty) ...[
        const EcoSectionHeader(title: 'Recycling campaigns'),
        ...otherCampaigns.map(campaignCard),
      ],
      if (otherCentres.isNotEmpty) ...[
        EcoSectionHeader(title: '${entries.length} ${entries.length == 1 ? 'centre' : 'centres'}, nearest first'),
        ...otherCentres.map(centreCard),
      ],
    ];
    return [
      for (final w in widgets) Padding(padding: const EdgeInsets.only(bottom: 12), child: w),
    ];
  }
}
