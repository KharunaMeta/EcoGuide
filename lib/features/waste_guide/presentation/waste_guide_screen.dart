import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/connectivity_cubit.dart';
import '../../../core/theme/eco_assets.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_art.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_illustrations.dart';
import '../../../core/widgets/eco_search_bar.dart';
import '../../../core/widgets/eco_states.dart';
import '../cubit/waste_guide_cubit.dart';
import '../data/waste_models.dart';

class WasteGuideScreen extends StatefulWidget {
  const WasteGuideScreen({super.key});

  @override
  State<WasteGuideScreen> createState() => _WasteGuideScreenState();
}

class _WasteGuideScreenState extends State<WasteGuideScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WasteGuideCubit>();
    final topInset = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          // Home search bar / "View all" can request focus or change filters.
          BlocListener<WasteGuideCubit, WasteGuideState>(
            listenWhen: (a, b) => a.focusRequest != b.focusRequest,
            listener: (_, __) => _focus.requestFocus(),
          ),
          BlocListener<WasteGuideCubit, WasteGuideState>(
            listenWhen: (a, b) => a.query != b.query && b.query != _controller.text,
            listener: (_, s) => _controller.text = s.query,
          ),
        ],
        child: BlocBuilder<WasteGuideCubit, WasteGuideState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Playful header: Sprout invites the user to search.
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(0, topInset + 10, 0, 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFD3F0A4), EcoColors.vanilla],
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
                  ),
                  child: EcoMaxWidth(
                    child: Padding(
                      padding: EcoSpacing.screenPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Waste Guide', style: EcoText.pageTitle),
                          SproutSays(
                            pose: SproutPose.hold,
                            message: 'What are you recycling today? Search, or pick a bin below!',
                            spriteHeight: 108,
                          ),
                          EcoSearchBar(
                            controller: _controller,
                            focusNode: _focus,
                            hint: 'Search items, e.g. battery',
                            onChanged: cubit.setQuery,
                            onSubmitted: (q) {
                              cubit.setQuery(q);
                              cubit.rememberSearch(q);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (state.categories.isNotEmpty)
                  EcoMaxWidth(
                    child: EcoChipRow(children: [
                      EcoFilterChip(
                        label: 'All',
                        selected: state.selectedCategoryId == null,
                        onSelected: () => cubit.selectCategory(null),
                      ),
                      for (final c in state.categories)
                        EcoFilterChip(
                          label: c.shortName,
                          selected: state.selectedCategoryId == c.id,
                          art: CategoryVisual.of(c).art,
                          onSelected: () => cubit.selectCategory(c.id),
                        ),
                    ]),
                  ),
                BlocBuilder<ConnectivityCubit, bool>(
                  builder: (context, online) => (!online || state.fromCache)
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 8, EcoSpacing.screen, 0),
                          child: const EcoOfflineBanner(),
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(child: _Body(state: state, controller: _controller, focus: _focus)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.controller, required this.focus});

  final WasteGuideState state;
  final TextEditingController controller;
  final FocusNode focus;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WasteGuideCubit>();

    switch (state.status) {
      case ViewStatus.initial:
      case ViewStatus.loading:
        return const EcoLoadingState();
      case ViewStatus.error:
        return EcoErrorState(
          message: state.errorMessage ?? 'We could not load the waste guide.',
          onRetry: cubit.load,
        );
      case ViewStatus.empty:
        return const EcoEmptyState(
          title: 'No guide entries yet',
          message: 'Waste guide information will appear here once it is available. Connect to the internet to download it.',
        );
      case ViewStatus.success:
        break;
    }

    return LayoutBuilder(builder: (context, box) {
      final hPad = ((box.maxWidth - EcoLayout.maxContentWidth) / 2).clamp(EcoSpacing.screen, 4000.0).toDouble();
      return _content(context, cubit, hPad, box.maxWidth);
    });
  }

  Widget _content(BuildContext context, WasteGuideCubit cubit, double hPad, double width) {
    // Searching or filtering -> result list.
    if (state.isFiltering) {
      final results = state.filteredItems;
      if (results.isEmpty) {
        return EcoEmptyState(
          title: 'No matches found',
          message: "We couldn't find an item for that. Try a different word or clear the filters.",
          actionLabel: 'Clear filters',
          onAction: cubit.clearFilters,
        );
      }
      return ListView.separated(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, EcoSpacing.xl),
        itemCount: results.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Text('${results.length} ${results.length == 1 ? 'result' : 'results'}', style: EcoText.caption);
          }
          final item = results[i - 1];
          return EcoWasteItemCard(
            item: item,
            category: state.categoryById(item.categoryId),
            onTap: () {
              cubit.rememberSearch(state.query);
              context.push(Routes.wasteItem(item.id));
            },
          );
        },
      );
    }

    // Browse mode.
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, EcoSpacing.xl),
      children: [
        if (state.recentSearches.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text('Recent searches', style: EcoText.section)),
              EcoTextButton(label: 'Clear', onPressed: cubit.clearRecentSearches, color: EcoColors.textSecondary),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in state.recentSearches)
                ActionChip(
                  avatar: const Icon(Icons.history_rounded, size: 18),
                  label: Text(q),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: EcoColors.border),
                  shape: const StadiumBorder(),
                  onPressed: () {
                    controller.text = q;
                    cubit.setQuery(q);
                  },
                ),
            ],
          ),
          const SizedBox(height: EcoSpacing.l),
        ],
        const EcoSectionHeader(title: 'Pick a bin'),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: EcoLayout.tileColumns(width),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.98,
          children: [
            for (var i = 0; i < state.categories.length; i++)
              EcoCategoryCard(
                category: state.categories[i],
                tilt: i.isEven ? -0.02 : 0.02,
                onTap: () => cubit.selectCategory(state.categories[i].id),
              ),
          ],
        ),
        const SizedBox(height: EcoSpacing.l),
        const EcoSectionHeader(title: 'Popular items'),
        const SizedBox(height: 8),
        for (final item in state.popularItems) ...[
          EcoWasteItemCard(
            item: item,
            category: state.categoryById(item.categoryId),
            onTap: () => context.push(Routes.wasteItem(item.id)),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        EcoOutlinedButton(
          label: 'Not listed? Scan it instead',
          iconAsset: EcoAssets.icon('scan'),
          onPressed: () => context.push(Routes.scanner),
        ),
        const SizedBox(height: EcoSpacing.m),
        const Center(child: EcoIllustration(EcoIllustrationType.bins, size: 120)),
      ],
    );
  }
}
