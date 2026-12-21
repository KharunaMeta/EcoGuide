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
import '../../../core/widgets/eco_art.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_states.dart';
import '../../history/cubit/history_cubit.dart';
import '../../recycling_centres/cubit/centres_cubit.dart';
import '../cubit/waste_guide_cubit.dart';
import '../data/waste_models.dart';

class WasteItemDetailsScreen extends StatelessWidget {
  const WasteItemDetailsScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WasteGuideCubit, WasteGuideState>(
      builder: (context, state) {
        final item = state.itemById(itemId);
        if (item == null) {
          final loading = state.status == ViewStatus.initial || state.status == ViewStatus.loading;
          return Scaffold(
            appBar: const EcoAppBar(title: 'Waste item'),
            body: loading
                ? const EcoLoadingState(itemCount: 3)
                : EcoErrorState(
                    title: 'Item not found',
                    message: 'This item is not in your saved waste guide. Try refreshing the guide.',
                    onRetry: () => context.read<WasteGuideCubit>().load(),
                  ),
          );
        }
        return _Content(item: item, category: state.categoryById(item.categoryId));
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.item, required this.category});

  final WasteItem item;
  final WasteCategory? category;

  bool get _isSpecial =>
      item.disposalStatus == DisposalStatus.specialHandling ||
      category?.id == 'hazardous' ||
      category?.id == 'ewaste';

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(category);
    final status = StatusStyles.disposal(item.disposalStatus);
    return Scaffold(
      appBar: const EcoAppBar(title: 'Waste item'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            Container(
              padding: const EdgeInsets.all(EcoSpacing.l),
              decoration: BoxDecoration(
                color: visual.background,
                borderRadius: BorderRadius.circular(EcoRadius.large),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: EcoShadows.card,
              ),
              child: Column(
                children: [
                  Container(
                    width: 152,
                    height: 152,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: EcoArt(EcoItemArt.forItem(item, category: category), semanticLabel: item.name),
                  ),
                  const SizedBox(height: 12),
                  Text(item.name, style: EcoText.pageTitle, textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  Text('Category: ${category?.name ?? 'Unknown'}', style: EcoText.bodySecondary.copyWith(color: EcoColors.textPrimary)),
                  const SizedBox(height: 10),
                  EcoStatusIndicator(label: item.disposalStatus.label, style: status),
                ],
              ),
            ),
            const SizedBox(height: EcoSpacing.m),
            if (item.description.isNotEmpty) Text(item.description, style: EcoText.body),
            if (item.warnings.isNotEmpty) ...[
              const SizedBox(height: EcoSpacing.m),
              EcoWarningBox(
                warnings: item.warnings,
                title: _isSpecial ? 'Handle with care' : 'Please note',
              ),
            ],
            if (item.preparationSteps.isNotEmpty) ...[
              const SizedBox(height: EcoSpacing.l),
              const EcoSectionHeader(title: 'Prepare it'),
              const SizedBox(height: 10),
              EcoStepList(steps: item.preparationSteps),
            ],
            if (item.disposalInstructions.isNotEmpty) ...[
              const SizedBox(height: EcoSpacing.m),
              const EcoSectionHeader(title: 'How to dispose of it'),
              const SizedBox(height: 10),
              EcoCard(
                color: EcoColors.softGreen.withValues(alpha: 0.45),
                borderColor: EcoColors.sage,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in item.disposalInstructions)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.check_circle_rounded, size: 18, color: EcoColors.primary),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(line, style: EcoText.body)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: EcoSpacing.m),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: EcoColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Last updated ${EcoFormat.date(item.updatedAt)}. ${item.source ?? 'Source not specified.'}',
                    style: EcoText.caption,
                  ),
                ),
              ],
            ),
            const SizedBox(height: EcoSpacing.l),
            EcoButton(
              label: 'Find suitable centres',
              icon: Icons.location_on_rounded,
              onPressed: () {
                final centres = context.read<CentresCubit>();
                centres.setQuery('');
                centres.setCategoryFilter(item.categoryId);
                context.go(Routes.nearby);
              },
            ),
            const SizedBox(height: 12),
            EcoOutlinedButton(
              label: "I've disposed of this correctly",
              icon: Icons.recycling_rounded,
              onPressed: () async {
                final ok = await EcoConfirmationDialog.show(
                  context,
                  title: 'Log this activity?',
                  message: 'Only confirm if you actually disposed of or recycled this item. It will appear in your activity history.',
                  confirmLabel: 'Yes, log it',
                );
                if (ok && context.mounted) {
                  await context.read<HistoryCubit>().confirmRecycling(item.id);
                  if (context.mounted) EcoToast.show(context, 'Added to your activity history.');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
