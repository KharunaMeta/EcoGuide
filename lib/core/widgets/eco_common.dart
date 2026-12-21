import 'package:flutter/material.dart';

import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import 'category_visuals.dart';
import 'eco_art.dart';
import 'eco_buttons.dart';

class EcoSectionHeader extends StatelessWidget {
  const EcoSectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Semantics(header: true, child: Text(title, style: EcoText.section))),
        if (actionLabel != null) EcoTextButton(label: actionLabel!, onPressed: onAction),
      ],
    );
  }
}

/// Pill filter chip. Optionally shows a tiny illustration ([art]) or icon.
class EcoFilterChip extends StatelessWidget {
  const EcoFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.art,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  /// Asset path of a small illustration shown before the label.
  final String? art;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label filter',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected ? EcoShadows.lip(EcoColors.meadowDark, depth: 3) : EcoShadows.lip(EcoColors.cardLip, depth: 3),
        ),
        child: Material(
          color: selected ? EcoColors.meadow : Colors.white,
          shape: StadiumBorder(side: BorderSide(color: selected ? EcoColors.meadow : EcoColors.border, width: 2)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onSelected,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: EdgeInsets.only(left: art != null ? 8 : 16, right: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (art != null) ...[
                      EcoArt(art!, width: 28, height: 28),
                      const SizedBox(width: 4),
                    ] else if (icon != null) ...[
                      Icon(icon, size: 17, color: selected ? Colors.white : EcoColors.textSecondary),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: EcoText.label.copyWith(color: selected ? Colors.white : EcoColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrolling row of filter chips.
class EcoChipRow extends StatelessWidget {
  const EcoChipRow({super.key, required this.children, this.padding = EcoSpacing.screenPadding});
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: children.length,
        separatorBuilder: (_, __) => const SizedBox(width: EcoSpacing.s),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );
  }
}

/// Icon + text pill. Always carries an icon so status never relies on colour alone.
class EcoStatusIndicator extends StatelessWidget {
  const EcoStatusIndicator({super.key, required this.label, required this.style, this.compact = false});

  final String label;
  final StatusStyle style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 4 : 6),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.foreground.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: compact ? 13 : 16, color: style.foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcoText.caption.copyWith(
                color: style.foreground,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 11.5 : 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded tile showing the category's illustration on its candy colour.
class CategoryIconBox extends StatelessWidget {
  const CategoryIconBox({super.key, required this.visual, this.size = 48, this.art});
  final CategoryVisual visual;
  final double size;

  /// Optional more specific illustration (e.g. the exact waste item).
  final String? art;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .08),
      decoration: BoxDecoration(
        color: visual.background,
        borderRadius: BorderRadius.circular(size * .34),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
      ),
      child: EcoArt(art ?? visual.art, fit: BoxFit.contain),
    );
  }
}

/// Tactile white card: warm border, solid lip underneath and a soft glow.
class EcoCard extends StatelessWidget {
  const EcoCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(EcoSpacing.m),
    this.color = Colors.white,
    this.semanticLabel,
    this.borderColor = EcoColors.border,
    this.shadows = EcoShadows.card,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color color;
  final String? semanticLabel;
  final Color borderColor;
  final List<BoxShadow> shadows;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(EcoRadius.card),
      side: BorderSide(color: borderColor, width: 2),
    );
    final card = Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(EcoRadius.card), boxShadow: shadows),
      child: Material(
        color: color,
        shape: shape,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                customBorder: shape,
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
    if (semanticLabel == null) return card;
    return Semantics(button: onTap != null, label: semanticLabel, child: card);
  }
}

/// Dialog helper: asks for confirmation before destructive actions.
class EcoConfirmationDialog extends StatelessWidget {
  const EcoConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.destructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => EcoConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: EcoColors.vanilla,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EcoRadius.large),
        side: const BorderSide(color: EcoColors.border, width: 2),
      ),
      title: Row(
        children: [
          const Sprout(SproutPose.head, height: 44),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: EcoText.section)),
        ],
      ),
      content: Text(message, style: EcoText.bodySecondary),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        EcoTextButton(label: cancelLabel, onPressed: () => Navigator.of(context).pop(false), color: EcoColors.textSecondary),
        EcoTextButton(
          label: confirmLabel,
          onPressed: () => Navigator.of(context).pop(true),
          color: destructive ? EcoColors.error : EcoColors.meadow,
        ),
      ],
    );
  }
}

/// Floating snackbar helpers (toasts).
class EcoToast {
  EcoToast._();

  static void show(BuildContext context, String message, {bool isError = false, SnackBarAction? action}) =>
      showOn(ScaffoldMessenger.of(context), message, isError: isError, action: action);

  /// Use when the calling screen may be disposed before the toast is shown
  /// (capture the messenger first).
  static void showOn(ScaffoldMessengerState messenger, String message,
      {bool isError = false, SnackBarAction? action}) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? EcoColors.error : EcoColors.deepForest,
        action: action,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
