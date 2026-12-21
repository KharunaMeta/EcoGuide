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
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<CentresCubit, CentresState>(
          listenWhen: (a, b) => a.query != b.query && b.query != _search.text,
          listener: (_, s) => _search.text = s.query,
          builder: (context, state) {
            // Filter chips: only categories that at least one centre accepts.
            final acceptedIds = {for (final c in state.centres) ...c.acceptedCategoryIds};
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
                    selected: state.categoryFilter == null,
                    onSelected: () => cubit.setCategoryFilter(null),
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
                    'Distances from ${state.referenceLabel}. Sample data: facilities are demonstration entries, not verified locations.',
                    style: EcoText.caption,
                  ),
                ),
                if (state.fromCache)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, 8),
                    child: const EcoOfflineBanner(message: 'Showing saved centres. Live map data may be unavailable offline.'),
                  ),
                Expanded(child: _Content(state: state, categories: guide.categories, onDirections: (c) => _directions(context, c))),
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
  const _Content({required this.state, required this.categories, required this.onDirections});

  final CentresState state;
  final List<WasteCategory> categories;
  final ValueChanged<RecyclingCentre> onDirections;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CentresCubit>();
    switch (state.status) {
      case ViewStatus.initial:
      case ViewStatus.loading:
        return const EcoLoadingState();
      case ViewStatus.error:
        return EcoErrorState(
          title: 'Could not load centres',
          message: state.errorMessage ?? 'Please check your connection and try again.',
          onRetry: cubit.load,
        );
      case ViewStatus.empty:
        return const EcoEmptyState(
          title: 'No centres yet',
          message: 'Recycling centre information will appear here once it is available.',
          illustration: EcoIllustrationType.map,
        );
      case ViewStatus.success:
        break;
    }

    final entries = state.visible;
    if (entries.isEmpty) {
      return EcoEmptyState(
        title: 'No matching centres',
        message: 'No centre matches these filters. Try a different material or clear the search.',
        illustration: EcoIllustrationType.map,
        actionLabel: 'Clear filters',
        onAction: () {
          cubit.setQuery('');
          cubit.setCategoryFilter(null);
        },
      );
    }

    void open(CentreEntry e) => context.push(Routes.centre(e.centre.id));

    if (state.viewMode == CentreViewMode.list) {
      return LayoutBuilder(builder: (context, box) {
        final hPad = ((box.maxWidth - EcoLayout.maxContentWidth) / 2).clamp(EcoSpacing.screen, 4000.0).toDouble();
        return ListView.separated(
          padding: EdgeInsets.fromLTRB(hPad, 6, hPad, EcoSpacing.xl),
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (_, i) => EcoCentreCard(
            entry: entries[i],
            categories: categories,
            onTap: () => open(entries[i]),
            onDirections: () => onDirections(entries[i].centre),
          ),
        );
      });
    }

    // Map mode: demo map + draggable bottom sheet of facility cards.
    final ordered = [
      ...entries.where((e) => e.centre.id == state.selectedId),
      ...entries.where((e) => e.centre.id != state.selectedId),
    ];
    return Stack(
      children: [
        Positioned.fill(
          child: EcoMapView(
            centres: [for (final e in entries) e.centre],
            refLat: state.refLat,
            refLng: state.refLng,
            showUser: true,
            selectedId: state.selectedId,
            onSelect: cubit.select,
          ),
        ),
        DraggableScrollableSheet(
          initialChildSize: 0.34,
          minChildSize: 0.13,
          maxChildSize: 0.88,
          snap: true,
          snapSizes: const [0.13, 0.34, 0.88],
          builder: (context, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: EcoColors.vanilla,
                borderRadius: BorderRadius.vertical(top: Radius.circular(EcoRadius.sheet)),
                border: Border(top: BorderSide(color: Colors.white, width: 3)),
                boxShadow: [BoxShadow(color: Color(0x33304528), blurRadius: 18, offset: Offset(0, -4))],
              ),
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 8, EcoSpacing.screen, EcoSpacing.xl),
                itemCount: ordered.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  if (i == 0) {
                    return Column(
                      children: [
                        Container(
                          width: 40,
                          height: 5,
                          decoration: BoxDecoration(color: EcoColors.sage, borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${entries.length} ${entries.length == 1 ? 'centre' : 'centres'}, nearest first',
                            style: EcoText.section,
                          ),
                        ),
                      ],
                    );
                  }
                  final e = ordered[i - 1];
                  return EcoCentreCard(
                    entry: e,
                    categories: categories,
                    highlighted: e.centre.id == state.selectedId,
                    onTap: () => open(e),
                    onDirections: () => onDirections(e.centre),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
