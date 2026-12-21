import 'package:flutter/material.dart';

import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';
import 'eco_buttons.dart';
import 'eco_illustrations.dart';

/// Friendly empty state with illustration and (optional) action.
class EcoEmptyState extends StatelessWidget {
  const EcoEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.illustration = EcoIllustrationType.empty,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final EcoIllustrationType illustration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(EcoSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EcoIllustration(illustration, size: 160),
            const SizedBox(height: EcoSpacing.m),
            Text(title, style: EcoText.section, textAlign: TextAlign.center),
            const SizedBox(height: EcoSpacing.s),
            Text(message, style: EcoText.bodySecondary, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: EcoSpacing.l),
              EcoButton(label: actionLabel!, onPressed: onAction, expanded: false),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lightweight shimmer-free skeleton list used while loading.
class EcoLoadingState extends StatelessWidget {
  const EcoLoadingState({super.key, this.itemCount = 5, this.message});

  final int itemCount;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: message ?? 'Loading',
      child: ListView.separated(
        padding: const EdgeInsets.all(EcoSpacing.screen),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: EcoSpacing.m),
        itemBuilder: (_, __) => const EcoSkeleton(height: 76),
      ),
    );
  }
}

/// A pulsing placeholder block.
class EcoSkeleton extends StatefulWidget {
  const EcoSkeleton({super.key, this.height = 20, this.width, this.radius = EcoRadius.card});

  final double height;
  final double? width;
  final double radius;

  @override
  State<EcoSkeleton> createState() => _EcoSkeletonState();
}

class _EcoSkeletonState extends State<EcoSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: Color.lerp(EcoColors.cream, EcoColors.border, _controller.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Clear explanation + Retry button.
class EcoErrorState extends StatelessWidget {
  const EcoErrorState({super.key, required this.message, this.onRetry, this.title = 'Something went wrong'});

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(EcoSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Sprout(SproutPose.error, height: 150),
            const SizedBox(height: EcoSpacing.m),
            Text(title, style: EcoText.section, textAlign: TextAlign.center),
            const SizedBox(height: EcoSpacing.s),
            Text(message, style: EcoText.bodySecondary, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: EcoSpacing.l),
              EcoButton(label: 'Try again', icon: Icons.refresh_rounded, onPressed: onRetry, expanded: false),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small banner shown when offline or when data comes from the cache.
class EcoOfflineBanner extends StatelessWidget {
  const EcoOfflineBanner({
    super.key,
    this.message = "You're offline. You can still browse saved waste information.",
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: EcoSpacing.m, vertical: 10),
        decoration: BoxDecoration(
          color: EcoColors.warningTint,
          borderRadius: BorderRadius.circular(EcoRadius.chip),
          border: Border.all(color: EcoColors.sunshine, width: 2),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off_rounded, size: 18, color: EcoColors.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: EcoText.caption.copyWith(color: const Color(0xFF6B4510), fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner for clearly-labelled demonstration content.
class EcoDemoNotice extends StatelessWidget {
  const EcoDemoNotice({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EcoColors.infoTint,
        borderRadius: BorderRadius.circular(EcoRadius.chip),
        border: Border.all(color: EcoColors.sky.withValues(alpha: 0.6), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF356A94)),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: EcoText.caption.copyWith(color: const Color(0xFF28506F)))),
        ],
      ),
    );
  }
}
