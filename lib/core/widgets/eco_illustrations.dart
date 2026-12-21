import 'package:flutter/material.dart';

import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';

/// Which illustration a legacy call site wants. Every type now resolves to
/// original artwork starring Sprout (see `assets/illustrations`).
enum EcoIllustrationType { bins, scan, map, success, empty, hero, report }

/// Illustrated state / header artwork. [size] is the artwork height.
class EcoIllustration extends StatelessWidget {
  const EcoIllustration(this.type, {super.key, this.size = 200, this.semanticLabel});

  final EcoIllustrationType type;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final label = semanticLabel ?? 'Decorative illustration';
    final Widget art;
    switch (type) {
      case EcoIllustrationType.bins:
        art = EcoArt(EcoAssets.bins, height: size * 0.9, width: size * 2.0, semanticLabel: label);
      case EcoIllustrationType.scan:
        art = Sprout(SproutPose.scan, height: size, semanticLabel: label);
      case EcoIllustrationType.map:
        art = Sprout(SproutPose.map, height: size, semanticLabel: label);
      case EcoIllustrationType.success:
        art = Sprout(SproutPose.celebrate, height: size, semanticLabel: label);
      case EcoIllustrationType.empty:
        art = Sprout(SproutPose.empty, height: size, semanticLabel: label);
      case EcoIllustrationType.hero:
        art = Sprout(SproutPose.wave, height: size, semanticLabel: label);
      case EcoIllustrationType.report:
        art = Sprout(SproutPose.point, height: size, semanticLabel: label);
    }
    return art;
  }
}

/// EcoGuide logo mark: Sprout's face on a pistachio disc.
class EcoLogo extends StatelessWidget {
  const EcoLogo({super.key, this.size = 72, this.background = EcoColors.pistachio, this.leaf = EcoColors.meadow});

  final double size;
  final Color background;
  final Color leaf;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'EcoGuide logo',
      image: true,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.1),
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: size * 0.05),
          boxShadow: EcoShadows.soft,
        ),
        child: EcoArt(EcoAssets.sprout(SproutPose.head), fit: BoxFit.contain),
      ),
    );
  }
}

/// Decorative organic circle used behind hero content.
class EcoBlobCircle extends StatelessWidget {
  const EcoBlobCircle({super.key, required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Section-style radius helper used by illustrated headers.
BorderRadius get ecoLargeRadius => BorderRadius.circular(EcoRadius.large);
