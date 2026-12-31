import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_assets.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_art.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../core/widgets/eco_states.dart';
import '../../recycling_centres/cubit/centres_cubit.dart';
import '../../waste_guide/cubit/waste_guide_cubit.dart';
import '../../waste_guide/data/waste_models.dart';
import '../cubit/scanner_cubit.dart';
import '../data/scan_models.dart';

const _aiStepsDisclaimer =
    'These steps were written by AI because this item is not in our guide yet. They may not be accurate. '
    'Steps for new items will be added to the guide in the future.';

class ScanResultScreen extends StatelessWidget {
  const ScanResultScreen({super.key});

  void _close(BuildContext context) {
    context.read<ScannerCubit>().reset();
    context.go(Routes.home);
  }

  void _scanAgain(BuildContext context) {
    context.read<ScannerCubit>().reset();
    // Stack is [tabs, scanner, result]; popping returns to the scanner.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.scanner);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScannerCubit, ScannerState>(
      builder: (context, state) {
        return Scaffold(
          appBar: _CloseAppBar(onClose: () => _close(context)),
          body: SafeArea(
            child: switch (state.status) {
              ScanStatus.result => _ResultBody(state: state, onScanAgain: () => _scanAgain(context)),
              ScanStatus.unidentified => _Fallback(
                  imagePath: state.imagePath,
                  title: "We couldn't identify this item",
                  message: "We couldn't identify this item. Try another photo or search the waste guide.",
                  onScanAgain: () => _scanAgain(context),
                ),
              ScanStatus.error => _Fallback(
                  imagePath: state.imagePath,
                  title: 'Identification unavailable',
                  message: state.errorMessage ?? 'Item identification is unavailable right now.',
                  onScanAgain: () => _scanAgain(context),
                  onRetry: () {
                    context.read<ScannerCubit>().identify();
                    context.pushReplacement(Routes.scanProcessing);
                  },
                ),
              _ => EcoEmptyState(
                  title: 'Nothing to show yet',
                  message: 'Scan an item to see what we think it is.',
                  actionLabel: 'Scan an item',
                  onAction: () => context.go(Routes.scanner),
                ),
            },
          ),
        );
      },
    );
  }
}

/// App bar with a close (X) action instead of back.
class _CloseAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CloseAppBar({super.key, required this.onClose});
  final VoidCallback onClose;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  @override
  Widget build(BuildContext context) => AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: kToolbarHeight + 4,
        title: Text('Scan result', style: EcoText.section),
        actions: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(side: BorderSide(color: EcoColors.border, width: 2)),
            child: IconButton(
              tooltip: 'Close',
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: const Icon(Icons.close_rounded, color: EcoColors.meadow),
              onPressed: onClose,
            ),
          ),
          const SizedBox(width: 14),
        ],
      );
}

/// The user's photo as a taped-on polaroid.
class _Polaroid extends StatelessWidget {
  const _Polaroid({required this.imagePath, this.label = 'Scanned item'});
  final String? imagePath;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Transform.rotate(
              angle: -0.02,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: EcoColors.border, width: 2),
                  boxShadow: EcoShadows.card,
                ),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: EcoImage(source: imagePath, radius: 6, semanticLabel: label),
                ),
              ),
            ),
            Positioned(
              top: -10,
              child: Transform.rotate(
                angle: 0.05,
                child: Container(
                  width: 78,
                  height: 24,
                  decoration: BoxDecoration(color: EcoColors.sunshine.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.state, required this.onScanAgain});

  final ScannerState state;
  final VoidCallback onScanAgain;

  @override
  Widget build(BuildContext context) {
    final result = state.result!;
    final guide = context.watch<WasteGuideCubit>().state;
    final matched = result.matchedWasteItemId == null ? null : guide.itemById(result.matchedWasteItemId!);
    final category = matched == null ? null : guide.categoryById(matched.categoryId);
    final answered = result.confirmationStatus == ConfirmationStatus.confirmed ||
        result.confirmationStatus == ConfirmationStatus.corrected;

    return LayoutBuilder(builder: (context, box) {
      final hPad = ((box.maxWidth - EcoLayout.maxContentWidth) / 2).clamp(EcoSpacing.screen, 4000.0).toDouble();
      return ListView(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, EcoSpacing.xl),
        children: [
          _Polaroid(imagePath: result.imagePath),
          const SizedBox(height: 16),
          if (result.isSimulated)
            const EcoDemoNotice(
              message: 'Demonstration result. This suggestion is simulated by the mock service and is not a real image analysis.',
            ),
          const SizedBox(height: EcoSpacing.m),
          if (!answered)
            SproutSays(
              pose: SproutPose.think,
              title: 'Hmm, let me look…',
              message: "I think it's a ${result.suggestedItem.toLowerCase()}! Does that look right to you?",
            )
          else
            SproutSays(
              pose: SproutPose.celebrate,
              title: result.confirmationStatus == ConfirmationStatus.corrected ? 'Thanks, updated!' : 'Great teamwork!',
              message: result.confirmationStatus == ConfirmationStatus.corrected
                  ? 'I have changed the item. Here is how to dispose of it.'
                  : 'Thanks for confirming. Here is how to dispose of it.',
            ),
          const SizedBox(height: 8),
          _ItemCard(
            name: result.suggestedItem,
            categoryName: result.suggestedCategory,
            art: matched == null ? null : EcoItemArt.forItem(matched, category: category),
            visual: category == null ? null : CategoryVisual.of(category),
          ),
          const SizedBox(height: EcoSpacing.l),
          if (!answered) ...[
            Text('Does this look correct?', style: EcoText.section),
            const SizedBox(height: 14),
            EcoButton(
              label: 'Yes, that is right!',
              icon: Icons.check_rounded,
              onPressed: () => context.read<ScannerCubit>().confirm(),
            ),
            const SizedBox(height: 8),
            EcoOutlinedButton(
              label: 'No, let me choose',
              icon: Icons.edit_outlined,
              onPressed: () => _chooseItem(context),
            ),
          ] else ...[
            Align(
              alignment: Alignment.centerRight,
              child: EcoTextButton(label: 'Change item', onPressed: () => _chooseItem(context)),
            ),
            if (matched != null) ...[
              Text('How to dispose of it', style: EcoText.section),
              const SizedBox(height: 10),
              _DisposalSummary(item: matched, category: category),
              const SizedBox(height: EcoSpacing.l),
              EcoButton(
                label: 'Find suitable centres',
                iconAsset: EcoAssets.icon('nearby'),
                onPressed: () {
                  final centres = context.read<CentresCubit>();
                  centres.setQuery('');
                  centres.setCategoryFilter(matched.categoryId);
                  context.read<ScannerCubit>().reset();
                  context.go(Routes.nearby);
                },
              ),
              const SizedBox(height: 8),
              EcoOutlinedButton(
                label: 'View full instructions',
                iconAsset: EcoAssets.icon('guide'),
                onPressed: () => context.push(Routes.wasteItem(matched.id)),
              ),
            ] else if (result.aiDisposalSteps.isNotEmpty) ...[
              Text('How to dispose of it', style: EcoText.section),
              const SizedBox(height: 10),
              const EcoDemoNotice(message: _aiStepsDisclaimer),
              const SizedBox(height: 10),
              _AiDisposalSteps(steps: result.aiDisposalSteps, warnings: result.aiWarnings),
            ] else
              EcoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('No verified instructions yet', style: EcoText.cardTitle),
                    const SizedBox(height: 4),
                    Text(
                      'We do not have a verified disposal guide for this item. Search the waste guide to find the closest match.',
                      style: EcoText.bodySecondary,
                    ),
                    const SizedBox(height: 12),
                    EcoButton(
                      label: 'Search the waste guide',
                      icon: Icons.search_rounded,
                      onPressed: () {
                        context.read<WasteGuideCubit>().requestSearchFocus();
                        context.go(Routes.guide);
                      },
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 6),
          Center(child: EcoTextButton(label: 'Scan again', onPressed: onScanAgain)),
        ],
      );
    });
  }

  Future<void> _chooseItem(BuildContext context) async {
    final guide = context.read<WasteGuideCubit>().state;
    final picked = await showModalBottomSheet<WasteItem>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ItemPickerSheet(items: guide.items, guide: guide),
    );
    if (picked != null && context.mounted) {
      final cat = guide.categoryById(picked.categoryId);
      context.read<ScannerCubit>().correct(picked, cat?.name ?? '');
    }
  }
}

/// Big illustrated card naming what was (probably) identified.
class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.name, required this.categoryName, this.art, this.visual});

  final String name;
  final String categoryName;
  final String? art;
  final CategoryVisual? visual;

  @override
  Widget build(BuildContext context) {
    final bg = visual?.background ?? EcoColors.butter;
    return EcoCard(
      padding: const EdgeInsets.all(14),
      semanticLabel: '$name. Category: $categoryName',
      child: Row(
        children: [
          Container(
            width: 104,
            height: 104,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: art == null ? const Sprout(SproutPose.think) : EcoArt(art!),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: EcoText.pageTitle.copyWith(fontSize: 24)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
                  child: Text(categoryName,
                      style: EcoText.label.copyWith(fontSize: 13, color: visual?.foreground ?? EcoColors.textPrimary)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisposalSummary extends StatelessWidget {
  const _DisposalSummary({required this.item, required this.category});
  final WasteItem item;
  final WasteCategory? category;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EcoStatusIndicator(label: item.disposalStatus.label, style: StatusStyles.disposal(item.disposalStatus)),
          const SizedBox(height: 12),
          for (final line in item.disposalInstructions.take(3)) _StepLine(line),
          if (item.warnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            EcoWarningBox(warnings: item.warnings, title: 'Please note'),
          ],
        ],
      ),
    );
  }
}

/// Steps Gemini wrote for an item that is not in the waste guide.
class _AiDisposalSteps extends StatelessWidget {
  const _AiDisposalSteps({required this.steps, required this.warnings});
  final List<String> steps;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in steps) _StepLine(line),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            EcoWarningBox(warnings: warnings, title: 'Please note'),
          ],
        ],
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 1),
            decoration: const BoxDecoration(color: EcoColors.pistachio, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 16, color: EcoColors.meadow),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: EcoText.body)),
        ],
      ),
    );
  }
}

class _ItemPickerSheet extends StatefulWidget {
  const _ItemPickerSheet({required this.items, required this.guide});
  final List<WasteItem> items;
  final WasteGuideState guide;

  @override
  State<_ItemPickerSheet> createState() => _ItemPickerSheetState();
}

class _ItemPickerSheetState extends State<_ItemPickerSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items.where((i) => i.name.toLowerCase().contains(_q.toLowerCase())).toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const EcoSheetTitle('Which item is it?'),
            Padding(
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, 12),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: const InputDecoration(hintText: 'Search the waste guide', prefixIcon: Icon(Icons.search_rounded)),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? const EcoEmptyState(title: 'No match', message: 'Try a different word.')
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.l),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => EcoWasteItemCard(
                        item: filtered[i],
                        category: widget.guide.categoryById(filtered[i].categoryId),
                        onTap: () => Navigator.of(context).pop(filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({
    required this.imagePath,
    required this.title,
    required this.message,
    required this.onScanAgain,
    this.onRetry,
  });

  final String? imagePath;
  final String title;
  final String message;
  final VoidCallback onScanAgain;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final hPad = ((box.maxWidth - EcoLayout.maxContentWidth) / 2).clamp(EcoSpacing.screen, 4000.0).toDouble();
      return ListView(
        padding: EdgeInsets.fromLTRB(hPad, 8, hPad, EcoSpacing.xl),
        children: [
          if (imagePath != null) ...[
            _Polaroid(imagePath: imagePath, label: 'Your photo'),
            const SizedBox(height: 16),
          ],
          SproutSays(pose: SproutPose.error, title: title, message: message, spriteHeight: 128),
          const SizedBox(height: EcoSpacing.l),
          if (onRetry != null) ...[
            EcoButton(label: 'Try again', icon: Icons.refresh_rounded, onPressed: onRetry),
            const SizedBox(height: 8),
          ],
          EcoButton(
            label: 'Scan again',
            iconAsset: EcoAssets.icon('scan'),
            onPressed: onScanAgain,
            backgroundColor: onRetry != null ? EcoColors.leaf : null,
          ),
          const SizedBox(height: 8),
          EcoOutlinedButton(
            label: 'Search the waste guide',
            icon: Icons.search_rounded,
            onPressed: () {
              context.read<ScannerCubit>().reset();
              context.read<WasteGuideCubit>().requestSearchFocus();
              context.go(Routes.guide);
            },
          ),
        ],
      );
    });
  }
}
