import 'package:flutter/material.dart';

import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'eco_art.dart';

const double _kButtonHeight = 56;
const double _kLip = 5;

Color _lipFor(Color c) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness - 0.16).clamp(0.0, 1.0)).toColor();
}

/// Chunky, tactile pill button: a solid "lip" sits under the face and the
/// button presses down when tapped.
class _ChunkyButton extends StatefulWidget {
  const _ChunkyButton({
    required this.onPressed,
    required this.color,
    required this.lipColor,
    required this.child,
    this.borderColor,
    this.expanded = true,
    this.height = _kButtonHeight,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final Color color;
  final Color lipColor;
  final Color? borderColor;
  final Widget child;
  final bool expanded;
  final double height;
  final String? semanticLabel;

  @override
  State<_ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<_ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final radius = BorderRadius.circular(widget.height / 2);
    final face = Material(
      color: widget.color,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: widget.borderColor == null ? BorderSide.none : BorderSide(color: widget.borderColor!, width: 2.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onPressed,
        onHighlightChanged: (v) => setState(() => _down = v),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: widget.height, minWidth: widget.expanded ? double.infinity : 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Center(widthFactor: widget.expanded ? null : 1, child: widget.child),
          ),
        ),
      ),
    );

    final down = _down && enabled;
    Widget button = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(0, down ? _kLip - 1 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: enabled ? EcoShadows.lip(widget.lipColor, depth: down ? 1 : _kLip) : null,
      ),
      child: face,
    );
    button = Padding(padding: const EdgeInsets.only(bottom: _kLip), child: button);
    if (!widget.expanded) button = IntrinsicWidth(child: button);
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: button,
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({required this.label, required this.color, this.icon, this.iconAsset, this.isLoading = false});

  final String label;
  final Color color;
  final IconData? icon;
  final String? iconAsset;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 3, color: color));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (iconAsset != null) ...[EcoArt(iconAsset!, width: 28, height: 28), const SizedBox(width: 8)],
        if (iconAsset == null && icon != null) ...[Icon(icon, size: 22, color: color), const SizedBox(width: 8)],
        Flexible(child: Text(label, textAlign: TextAlign.center, style: EcoText.button.copyWith(color: color))),
      ],
    );
  }
}

/// Primary filled button (Meadow Green by default).
class EcoButton extends StatelessWidget {
  const EcoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAsset,
    this.isLoading = false,
    this.expanded = true,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Optional illustrated icon (asset path) shown instead of [icon].
  final String? iconAsset;
  final bool isLoading;
  final bool expanded;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bg = enabled ? (backgroundColor ?? EcoColors.meadow) : EcoColors.border;
    final fg = !enabled
        ? EcoColors.textMuted
        : (foregroundColor ?? (bg.computeLuminance() > 0.45 ? EcoColors.deepForest : Colors.white));
    final lip = enabled ? (backgroundColor == null ? EcoColors.meadowDark : _lipFor(bg)) : EcoColors.cardLip;
    return _ChunkyButton(
      onPressed: onPressed == null ? null : (isLoading ? () {} : onPressed),
      color: bg,
      lipColor: lip,
      expanded: expanded,
      child: _ButtonContent(label: label, color: fg, icon: icon, iconAsset: iconAsset, isLoading: isLoading),
    );
  }
}

/// Secondary button: white face with a coloured outline.
class EcoOutlinedButton extends StatelessWidget {
  const EcoOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAsset,
    this.expanded = true,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? iconAsset;
  final bool expanded;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = onPressed == null ? EcoColors.textMuted : (color ?? EcoColors.meadow);
    return _ChunkyButton(
      onPressed: onPressed,
      color: Colors.white,
      lipColor: onPressed == null ? EcoColors.cardLip : EcoColors.cardLip,
      borderColor: onPressed == null ? EcoColors.border : c.withValues(alpha: 0.85),
      expanded: expanded,
      child: _ButtonContent(label: label, color: c, icon: icon, iconAsset: iconAsset),
    );
  }
}

/// Low-emphasis text button with a 48 dp touch target.
class EcoTextButton extends StatelessWidget {
  const EcoTextButton({super.key, required this.label, required this.onPressed, this.color});

  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color ?? EcoColors.meadow,
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
          textStyle: EcoText.button.copyWith(fontSize: 15),
        ),
        child: Text(label),
      );
}
