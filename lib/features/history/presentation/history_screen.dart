import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_states.dart';
import '../../waste_guide/cubit/waste_guide_cubit.dart';
import '../cubit/history_cubit.dart';
import '../data/history_models.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.initialFilter});

  /// 'scanned' or 'confirmed' (from the Profile shortcuts).
  final String? initialFilter;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<HistoryCubit>();
      switch (widget.initialFilter) {
        case 'scanned':
          cubit.setFilter(ActivityType.scanned);
        case 'confirmed':
          cubit.setFilter(ActivityType.confirmedRecycling);
        default:
          cubit.setFilter(null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final guide = context.watch<WasteGuideCubit>().state;
    return Scaffold(
      appBar: const EcoAppBar(title: 'Activity history'),
      body: SafeArea(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            final cubit = context.read<HistoryCubit>();
            switch (state.status) {
              case ViewStatus.initial:
              case ViewStatus.loading:
                return const EcoLoadingState();
              case ViewStatus.error:
                return EcoErrorState(message: state.errorMessage ?? 'We could not load your activity.', onRetry: cubit.load);
              case ViewStatus.empty:
                return EcoEmptyState(
                  title: 'No activity yet',
                  message: 'Scan an item or confirm that you recycled something, and it will show up here.',
                  actionLabel: 'Scan an item',
                  onAction: () => context.push(Routes.scanner),
                );
              case ViewStatus.success:
                break;
            }
            final items = state.filtered;
            return Column(
              children: [
                EcoChipRow(children: [
                  EcoFilterChip(label: 'All', selected: state.filter == null, onSelected: () => cubit.setFilter(null)),
                  EcoFilterChip(
                    label: 'Scanned items',
                    selected: state.filter == ActivityType.scanned,
                    onSelected: () => cubit.setFilter(ActivityType.scanned),
                  ),
                  EcoFilterChip(
                    label: 'Recycling confirmed',
                    selected: state.filter == ActivityType.confirmedRecycling,
                    onSelected: () => cubit.setFilter(ActivityType.confirmedRecycling),
                  ),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 10, EcoSpacing.screen, 4),
                  child: Text(
                    'Scanning an item does not mean it was recycled. Only items you confirm are counted as recycling.',
                    style: EcoText.caption,
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? EcoEmptyState(
                          title: 'Nothing here',
                          message: 'No activity of this type yet.',
                          actionLabel: 'Show all',
                          onAction: () => cubit.setFilter(null),
                        )
                      : RefreshIndicator(
                          color: EcoColors.forest,
                          onRefresh: () => cubit.load(silent: true),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 8, EcoSpacing.screen, EcoSpacing.xl),
                            itemCount: items.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final a = items[i];
                              final item = guide.itemById(a.wasteItemId);
                              final cat = item == null ? null : guide.categoryById(item.categoryId);
                              final confirmed = a.activityType == ActivityType.confirmedRecycling;
                              return EcoCard(
                                padding: const EdgeInsets.all(12),
                                onTap: item == null ? null : () => context.push(Routes.wasteItem(item.id)),
                                child: Row(
                                  children: [
                                    CategoryIconBox(visual: CategoryVisual.of(cat), size: 48),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item?.name ?? 'Unknown item', style: EcoText.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                                          Text('${cat?.name ?? 'Uncategorised'} · ${EcoFormat.date(a.createdAt)}',
                                              style: EcoText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 6),
                                          EcoStatusIndicator(
                                            label: a.activityType.label,
                                            compact: true,
                                            style: confirmed
                                                ? const StatusStyle(EcoColors.successTint, EcoColors.success, Icons.recycling_rounded)
                                                : const StatusStyle(EcoColors.infoTint, Color(0xFF356A94), Icons.center_focus_strong_rounded),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (item != null) const Icon(Icons.chevron_right_rounded, color: EcoColors.textSecondary),
                                  ],
                                ),
                              );
                            },
                          ),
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
