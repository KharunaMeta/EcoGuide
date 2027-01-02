import 'package:flutter/material.dart';

import '../../features/waste_guide/data/waste_models.dart';
import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';

/// Shows a bundled illustration. Decorative by default (hidden from screen
/// readers) unless a [semanticLabel] is given. Never throws if an asset is
/// missing: it simply renders an empty box.
class EcoArt extends StatelessWidget {
  const EcoArt(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticLabel,
    this.opacity,
  });

  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final String? semanticLabel;
  final double? opacity;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      opacity: opacity == null ? null : AlwaysStoppedAnimation<double>(opacity!),
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      errorBuilder: (_, __, ___) => SizedBox(width: width, height: height),
    );
  }
}

/// Sprout, the EcoGuide mascot.
class Sprout extends StatelessWidget {
  const Sprout(this.pose, {super.key, this.height = 140, this.semanticLabel});

  final SproutPose pose;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return EcoArt(EcoAssets.sprout(pose), height: height, semanticLabel: semanticLabel);
  }
}

/// Illustration lookups for waste objects.
class EcoItemArt {
  EcoItemArt._();

  /// Illustration for a category (by its iconKey).
  static String forCategory(WasteCategory? category) =>
      EcoAssets.item(EcoAssets.categoryArt[category?.iconKey] ?? 'trashbag');

  /// Most specific illustration available for an item.
  static String forItem(WasteItem item, {WasteCategory? category}) {
    final byId = EcoAssets.itemArtById[item.id];
    if (byId != null) return EcoAssets.item(byId);
    final name = item.name.toLowerCase();
    for (final e in EcoAssets.itemArtByKeyword.entries) {
      if (name.contains(e.key)) return EcoAssets.item(e.value);
    }
    return forCategory(category);
  }
}

enum BubbleTail { left, right, bottomLeft, bottomRight, none }

/// Speech bubble for Sprout's messages.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({
    super.key,
    required this.child,
    this.tail = BubbleTail.left,
    this.color = Colors.white,
    this.borderColor = EcoColors.border,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.radius = 22,
  });

  final Widget child;
  final BubbleTail tail;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;
  final double radius;

  static const double _tail = 12;

  @override
  Widget build(BuildContext context) {
    final extra = EdgeInsets.only(
      left: tail == BubbleTail.left ? _tail : 0,
      right: tail == BubbleTail.right ? _tail : 0,
      bottom: (tail == BubbleTail.bottomLeft || tail == BubbleTail.bottomRight) ? _tail : 0,
    );
    return CustomPaint(
      painter: _BubblePainter(tail: tail, color: color, borderColor: borderColor, radius: radius),
      child: Padding(padding: padding + extra, child: child),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.tail, required this.color, required this.borderColor, required this.radius});

  final BubbleTail tail;
  final Color color;
  final Color borderColor;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const t = SpeechBubble._tail;
    final body = Rect.fromLTRB(
      tail == BubbleTail.left ? t : 0,
      0,
      size.width - (tail == BubbleTail.right ? t : 0),
      size.height - ((tail == BubbleTail.bottomLeft || tail == BubbleTail.bottomRight) ? t : 0),
    );
    // A short bubble (one line of small text) cannot have corners bigger than half its height.
    final radius = this.radius > body.height / 2 ? body.height / 2 : this.radius;
    var path = Path()..addRRect(RRect.fromRectAndRadius(body, Radius.circular(radius)));
    final tailPath = Path();
    switch (tail) {
      case BubbleTail.left:
        {
          final y = body.center.dy.clamp(body.top + radius, body.bottom - radius).toDouble();
          tailPath
            ..moveTo(body.left + 2, y - 10)
            ..quadraticBezierTo(body.left - t * .4, y, 0, y + 6)
            ..quadraticBezierTo(body.left + 2, y + 8, body.left + 2, y + 12)
            ..close();
        }
      case BubbleTail.right:
        {
          final y = body.center.dy.clamp(body.top + radius, body.bottom - radius).toDouble();
          tailPath
            ..moveTo(body.right - 2, y - 10)
            ..quadraticBezierTo(body.right + t * .4, y, size.width, y + 6)
            ..quadraticBezierTo(body.right - 2, y + 8, body.right - 2, y + 12)
            ..close();
        }
      case BubbleTail.bottomLeft:
        {
          final x = body.left + radius + 6;
          tailPath
            ..moveTo(x, body.bottom - 2)
            ..quadraticBezierTo(x - 2, body.bottom + t * .8, x - 12, size.height)
            ..quadraticBezierTo(x + 14, body.bottom + 4, x + 20, body.bottom - 2)
            ..close();
        }
      case BubbleTail.bottomRight:
        {
          final x = body.right - radius - 6;
          tailPath
            ..moveTo(x, body.bottom - 2)
            ..quadraticBezierTo(x + 2, body.bottom + t * .8, x + 12, size.height)
            ..quadraticBezierTo(x - 14, body.bottom + 4, x - 20, body.bottom - 2)
            ..close();
        }
      case BubbleTail.none:
        break;
    }
    if (tail != BubbleTail.none) path = Path.combine(PathOperation.union, path, tailPath);

    canvas.drawPath(path.shift(const Offset(0, 3)), Paint()..color = EcoColors.cardLip);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) =>
      old.tail != tail || old.color != color || old.borderColor != borderColor || old.radius != radius;
}

/// Row with Sprout and a speech bubble, used as the friendly header of screens.
class SproutSays extends StatelessWidget {
  const SproutSays({
    super.key,
    required this.pose,
    required this.message,
    this.title,
    this.spriteHeight = 112,
    this.tail = BubbleTail.left,
  });

  final SproutPose pose;
  final String message;
  final String? title;
  final double spriteHeight;
  final BubbleTail tail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Sprout(pose, height: spriteHeight),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: SpeechBubble(
              tail: tail,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Text(title!, style: EcoText.cardTitle),
                    const SizedBox(height: 2),
                  ],
                  Text(message, style: EcoText.bodySecondary.copyWith(color: EcoColors.textPrimary)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Constrains children to a comfortable reading width and centres them
/// (keeps phone layouts from stretching on tablets).
class EcoMaxWidth extends StatelessWidget {
  const EcoMaxWidth({super.key, required this.child, this.maxWidth = EcoLayout.maxContentWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}
