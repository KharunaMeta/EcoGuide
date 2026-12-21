import 'package:flutter/material.dart';

import '../../features/notifications/data/notification_models.dart';
import '../../features/recycling_centres/data/centre_models.dart';
import '../../features/reminders/data/reminder_models.dart';
import '../../features/reports/data/report_models.dart';
import '../../features/waste_guide/data/waste_models.dart';
import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';
import '../utils/formatters.dart';
import 'category_visuals.dart';
import 'eco_art.dart';
import 'eco_buttons.dart';
import 'eco_common.dart';
import 'eco_illustrations.dart';
import 'eco_image.dart';

Color _lip(Color c, [double amount = 0.14]) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

/// Illustrated candy-coloured category tile (Home shortcuts, Guide grid).
/// The object peeks out of the tile; label sits underneath.
class EcoCategoryCard extends StatelessWidget {
  const EcoCategoryCard({super.key, required this.category, required this.onTap, this.selected = false, this.tilt = 0});

  final WasteCategory category;
  final VoidCallback onTap;
  final bool selected;

  /// Small playful rotation in radians (kept tiny so text stays readable).
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final v = CategoryVisual.of(category);
    final radius = BorderRadius.circular(EcoRadius.card);
    return Semantics(
      button: true,
      selected: selected,
      label: '${category.name} category',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: tilt,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [BoxShadow(color: _lip(v.background), offset: const Offset(0, 5))],
          ),
          child: Material(
            color: v.background,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: selected ? EcoColors.meadow : Colors.white, width: selected ? 3.5 : 3),
            ),
            child: InkWell(
              customBorder: RoundedRectangleBorder(borderRadius: radius),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: EcoArt(v.art, fit: BoxFit.contain)),
                    const SizedBox(height: 2),
                    Text(
                      category.shortName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: EcoText.label.copyWith(color: v.foreground),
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

class EcoWasteItemCard extends StatelessWidget {
  const EcoWasteItemCard({super.key, required this.item, required this.category, required this.onTap});

  final WasteItem item;
  final WasteCategory? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = CategoryVisual.of(category);
    final status = StatusStyles.disposal(item.disposalStatus);
    return EcoCard(
      onTap: onTap,
      semanticLabel: '${item.name}, ${category?.name ?? ''}, ${item.disposalStatus.label}',
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CategoryIconBox(visual: v, size: 68, art: EcoItemArt.forItem(item, category: category)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: EcoText.cardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(category?.name ?? '', style: EcoText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: EcoStatusIndicator(label: item.disposalStatus.label, style: status, compact: true),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(color: EcoColors.softGreen, shape: BoxShape.circle),
            child: const Icon(Icons.chevron_right_rounded, color: EcoColors.meadow),
          ),
        ],
      ),
    );
  }
}

/// Recycling-centre card: illustrated station, distance sticker, accepted
/// materials as little illustrated chips. Decorative artwork only; the facility
/// data underneath is whatever the repository returns.
class EcoCentreCard extends StatelessWidget {
  const EcoCentreCard({
    super.key,
    required this.entry,
    required this.categories,
    required this.onTap,
    this.onDirections,
    this.highlighted = false,
  });

  final CentreEntry entry;
  final List<WasteCategory> categories;
  final VoidCallback onTap;
  final VoidCallback? onDirections;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = entry.centre;
    final accepted = categories.where((cat) => c.accepts(cat.id)).toList();
    return EcoCard(
      onTap: onTap,
      color: highlighted ? const Color(0xFFF4FBE6) : Colors.white,
      borderColor: highlighted ? EcoColors.leaf : EcoColors.border,
      semanticLabel: '${c.name}, ${entry.distanceKm == null ? '' : EcoFormat.distance(entry.distanceKm!)} away',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: EcoColors.turquoise.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: EcoArt(EcoAssets.station),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: EcoText.cardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(c.address, style: EcoText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (entry.distanceKm != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: EcoColors.sunshine,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: EcoShadows.lip(EcoColors.sunshineDark, depth: 2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.directions_walk_rounded, size: 15, color: EcoColors.deepForest),
                            const SizedBox(width: 4),
                            Text(EcoFormat.distance(entry.distanceKm!),
                                style: EcoText.label.copyWith(fontSize: 13, color: EcoColors.deepForest)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final cat in accepted) _MiniCategory(category: cat)],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 17, color: EcoColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(c.operatingHours, style: EcoText.caption, maxLines: 2, overflow: TextOverflow.ellipsis)),
            ],
          ),
          if (c.isDemo) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: EcoColors.infoTint, borderRadius: BorderRadius.circular(999)),
              child: Text('Demonstration facility',
                  style: EcoText.caption.copyWith(color: const Color(0xFF28506F), fontWeight: FontWeight.w800)),
            ),
          ],
          if (onDirections != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: EcoOutlinedButton(label: 'Directions', icon: Icons.directions_rounded, onPressed: onDirections, expanded: false),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniCategory extends StatelessWidget {
  const _MiniCategory({required this.category});
  final WasteCategory category;

  @override
  Widget build(BuildContext context) {
    final v = CategoryVisual.of(category);
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
      decoration: BoxDecoration(color: v.background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          EcoArt(v.art, width: 22, height: 22),
          const SizedBox(width: 4),
          Text(category.shortName, style: EcoText.caption.copyWith(fontSize: 12, fontWeight: FontWeight.w800, color: v.foreground)),
        ],
      ),
    );
  }
}

/// Wide quick-action tile.
class EcoFeatureCard extends StatelessWidget {
  const EcoFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.background = EcoColors.softGreen,
    this.iconColor = EcoColors.forest,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color background;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      onTap: onTap,
      semanticLabel: '$title. $subtitle',
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(title, style: EcoText.cardTitle.copyWith(fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(subtitle, style: EcoText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

/// Eco tip told by Sprout in a speech bubble.
class EcoTipCard extends StatelessWidget {
  const EcoTipCard({super.key, required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: Sprout(SproutPose.think, height: 96, semanticLabel: 'Sprout the kitten'),
        ),
        Expanded(
          child: SpeechBubble(
            tail: BubbleTail.left,
            color: const Color(0xFFFFF3C9),
            borderColor: EcoColors.sunshine,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lightbulb_rounded, size: 18, color: Color(0xFFB07800)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(title, style: EcoText.cardTitle)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(body, style: EcoText.bodySecondary.copyWith(color: EcoColors.textPrimary)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class EcoReminderCard extends StatelessWidget {
  const EcoReminderCard({super.key, required this.reminder, this.onToggle, this.onTap, this.onDelete, this.compact = false});

  final CollectionReminder reminder;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final d = reminder.scheduledDateTime;
    return EcoCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 56,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: EcoColors.softGreen, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Text(EcoFormat.dayLabel(d) == 'Today' || EcoFormat.dayLabel(d) == 'Tomorrow' ? EcoFormat.dayLabel(d) : _month(d),
                    style: EcoText.caption.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: EcoColors.forest),
                    maxLines: 1),
                Text('${d.day}', style: EcoText.section.copyWith(color: EcoColors.forest)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.title, style: EcoText.cardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${EcoFormat.weekdayDate(d)} · ${EcoFormat.time(d)}', style: EcoText.caption),
                const SizedBox(height: 4),
                Text(reminder.source.label,
                    style: EcoText.caption.copyWith(
                        color: reminder.source == ReminderSource.demo ? const Color(0xFF356A94) : EcoColors.forest,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (onToggle != null)
            Switch(
              value: reminder.isEnabled,
              activeColor: EcoColors.forest,
              onChanged: onToggle,
            ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete reminder',
              icon: const Icon(Icons.delete_outline_rounded, color: EcoColors.textSecondary),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }

  static String _month(DateTime d) => EcoFormat.date(d).split(' ')[1].toUpperCase();
}

class EcoReportCard extends StatelessWidget {
  const EcoReportCard({super.key, required this.report, required this.onTap});

  final WasteReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      semanticLabel: '${report.category.label}, ${report.status.label}, ${EcoFormat.date(report.createdAt)}',
      child: Row(
        children: [
          EcoImage(
            source: report.imageUrl,
            width: 64,
            height: 64,
            radius: 14,
            fallbackIcon: report.category.icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.category.label, style: EcoText.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${report.reference} · ${EcoFormat.date(report.createdAt)}', style: EcoText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: EcoStatusIndicator(label: report.status.label, style: StatusStyles.report(report.status), compact: true),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: EcoColors.textSecondary),
        ],
      ),
    );
  }
}

class EcoNotificationTile extends StatelessWidget {
  const EcoNotificationTile({super.key, required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = StatusStyles.notification(notification.type);
    final unread = !notification.isRead;
    return Semantics(
      button: true,
      label: '${unread ? 'Unread. ' : ''}${notification.title}. ${notification.message}',
      excludeSemantics: true,
      child: Material(
        color: unread ? Colors.white : EcoColors.ivory,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(EcoRadius.card),
          side: BorderSide(color: unread ? EcoColors.sage : EcoColors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EcoRadius.card)),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: style.background, borderRadius: BorderRadius.circular(14)),
                  child: Icon(style.icon, color: style.foreground, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(notification.title,
                                style: EcoText.cardTitle.copyWith(fontWeight: unread ? FontWeight.w700 : FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                          if (unread)
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.only(left: 8),
                              decoration: const BoxDecoration(color: EcoColors.primary, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(notification.message, style: EcoText.bodySecondary),
                      const SizedBox(height: 4),
                      Text(EcoFormat.relative(notification.createdAt), style: EcoText.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Image slot with camera/gallery actions, preview and remove.
class EcoImageUpload extends StatelessWidget {
  const EcoImageUpload({
    super.key,
    required this.imagePath,
    required this.onCamera,
    required this.onGallery,
    this.onRemove,
    this.errorText,
  });

  final String? imagePath;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback? onRemove;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imagePath == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(EcoSpacing.m),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(EcoRadius.card),
              border: Border.all(color: errorText == null ? EcoColors.border : EcoColors.error, width: 1.5),
            ),
            child: Column(
              children: [
                const Icon(Icons.add_a_photo_outlined, size: 32, color: EcoColors.primary),
                const SizedBox(height: 8),
                Text('Add a photo of the issue', style: EcoText.label),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: EcoOutlinedButton(label: 'Camera', icon: Icons.photo_camera_outlined, onPressed: onCamera)),
                    const SizedBox(width: 12),
                    Expanded(child: EcoOutlinedButton(label: 'Gallery', icon: Icons.photo_library_outlined, onPressed: onGallery)),
                  ],
                ),
              ],
            ),
          )
        else
          Stack(
            children: [
              EcoImage(source: imagePath, width: double.infinity, height: 190, radius: EcoRadius.card, semanticLabel: 'Selected photo'),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Remove photo',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: onRemove,
                  ),
                ),
              ),
            ],
          ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: EcoText.caption.copyWith(color: EcoColors.error)),
        ],
      ],
    );
  }
}

/// Reusable bottom sheet title bar (sheet handle comes from the theme).
class EcoSheetTitle extends StatelessWidget {
  const EcoSheetTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, 12),
        child: Align(alignment: Alignment.centerLeft, child: Text(text, style: EcoText.section)),
      );
}

/// Illustrated warning box. Visually distinct from ordinary info content.
class EcoWarningBox extends StatelessWidget {
  const EcoWarningBox({super.key, required this.warnings, this.title = 'Important warning'});
  final List<String> warnings;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(EcoSpacing.m),
      decoration: BoxDecoration(
        color: EcoColors.warningTint,
        borderRadius: BorderRadius.circular(EcoRadius.card),
        border: Border.all(color: EcoColors.warning, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.warning_amber_rounded, color: EcoColors.warning),
            const SizedBox(width: 8),
            Text(title, style: EcoText.cardTitle.copyWith(color: const Color(0xFF6B4510))),
          ]),
          const SizedBox(height: 8),
          for (final w in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(Icons.circle, size: 6, color: EcoColors.warning),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(w, style: EcoText.body.copyWith(color: const Color(0xFF4F3410)))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Numbered step list.
class EcoStepList extends StatelessWidget {
  const EcoStepList({super.key, required this.steps});
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: EcoColors.meadow,
                    shape: BoxShape.circle,
                    boxShadow: EcoShadows.lip(EcoColors.meadowDark, depth: 3),
                  ),
                  child: Text('${i + 1}', style: EcoText.label.copyWith(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(steps[i], style: EcoText.body))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Small empty-illustration inline used inside cards.
class EcoInlineEmpty extends StatelessWidget {
  const EcoInlineEmpty({super.key, required this.message, this.actionLabel, this.onAction});
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const EcoIllustration(EcoIllustrationType.empty, size: 90),
        Text(message, style: EcoText.bodySecondary, textAlign: TextAlign.center),
        if (actionLabel != null) EcoTextButton(label: actionLabel!, onPressed: onAction),
      ],
    );
  }
}
