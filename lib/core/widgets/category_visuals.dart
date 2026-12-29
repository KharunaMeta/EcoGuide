import 'package:flutter/material.dart';

import '../../features/notifications/data/notification_models.dart';
import '../../features/reports/data/report_models.dart';
import '../../features/waste_guide/data/waste_models.dart';
import '../theme/eco_assets.dart';
import '../theme/eco_colors.dart';

/// Candy colours + illustration + icon per waste category. These are UI
/// identifiers only — they are NOT official recycling-bin colours. Artwork and
/// labels are always shown too, so colour is never the only signal.
class CategoryVisual {
  const CategoryVisual({required this.background, required this.foreground, required this.icon, required this.art});

  final Color background;
  final Color foreground;
  final IconData icon;

  /// Asset path of the category's cute object illustration.
  final String art;

  static const Map<String, (Color, Color)> _colours = {
    'powder': (Color(0xFFCFE6FA), Color(0xFF2B5F8A)),
    'butter': (Color(0xFFFFE7A0), Color(0xFF7A5A0F)),
    'softGreen': (Color(0xFFD6F0B8), EcoColors.forest),
    'steel': (Color(0xFFDCEAEE), Color(0xFF4A5A63)),
    'lavender': (Color(0xFFE6DAF8), Color(0xFF5B4A8A)),
    'olive': (Color(0xFFE2F0B4), Color(0xFF4F6320)),
    'peach': (Color(0xFFFFD9BC), Color(0xFF9A4B2A)),
    'rose': (Color(0xFFFFD6E3), Color(0xFF8A3D62)),
    'grey': (Color(0xFFE6E8DA), Color(0xFF55605A)),
  };

  static const Map<String, IconData> _icons = {
    'paper': Icons.description_rounded,
    'plastic': Icons.local_drink_rounded,
    'glass': Icons.liquor_rounded,
    'metal': Icons.hardware_rounded,
    'ewaste': Icons.smartphone_rounded,
    'organic': Icons.eco_rounded,
    'hazardous': Icons.warning_amber_rounded,
    'textiles': Icons.checkroom_rounded,
    'general': Icons.delete_outline_rounded,
  };

  static CategoryVisual fromKeys(String iconKey, String colourKey) {
    final colours = _colours[colourKey] ?? _colours['grey']!;
    return CategoryVisual(
      background: colours.$1,
      foreground: colours.$2,
      icon: _icons[iconKey] ?? Icons.recycling_rounded,
      art: EcoAssets.item(EcoAssets.categoryArt[iconKey] ?? 'trashbag'),
    );
  }

  static CategoryVisual of(WasteCategory? category) =>
      category == null ? fromKeys('general', 'grey') : fromKeys(category.iconKey, category.colourKey);
}

/// Background / foreground / icon for a status badge.
class StatusStyle {
  const StatusStyle(this.background, this.foreground, this.icon);
  final Color background;
  final Color foreground;
  final IconData icon;
}

class StatusStyles {
  StatusStyles._();

  static StatusStyle disposal(DisposalStatus s) {
    switch (s) {
      case DisposalStatus.recyclable:
        return const StatusStyle(EcoColors.successTint, EcoColors.success, Icons.recycling_rounded);
      case DisposalStatus.conditional:
        return const StatusStyle(EcoColors.infoTint, Color(0xFF356A94), Icons.rule_rounded);
      case DisposalStatus.specialHandling:
        return const StatusStyle(EcoColors.warningTint, EcoColors.warning, Icons.warning_amber_rounded);
      case DisposalStatus.compostable:
        return const StatusStyle(Color(0xFFE4EBCB), Color(0xFF4F6320), Icons.eco_rounded);
      case DisposalStatus.general:
        return const StatusStyle(Color(0xFFE8E9E6), Color(0xFF55605A), Icons.delete_outline_rounded);
    }
  }

  static StatusStyle report(ReportStatus s) {
    switch (s) {
      case ReportStatus.submitted:
        return const StatusStyle(EcoColors.infoTint, Color(0xFF356A94), Icons.send_rounded);
      case ReportStatus.underReview:
        return const StatusStyle(EcoColors.warningTint, EcoColors.warning, Icons.hourglass_top_rounded);
      case ReportStatus.approved:
        return const StatusStyle(EcoColors.successTint, EcoColors.success, Icons.check_circle_rounded);
      case ReportStatus.rejected:
        return const StatusStyle(EcoColors.errorTint, EcoColors.error, Icons.cancel_rounded);
    }
  }

  static StatusStyle notification(NotificationType t) {
    switch (t) {
      case NotificationType.collectionReminder:
        return const StatusStyle(EcoColors.softGreen, EcoColors.forest, Icons.event_available_rounded);
      case NotificationType.reportUpdate:
        return const StatusStyle(EcoColors.powder, Color(0xFF2B5F8A), Icons.assignment_turned_in_rounded);
      case NotificationType.announcement:
        return const StatusStyle(EcoColors.butter, Color(0xFF7A5A0F), Icons.tips_and_updates_rounded);
      case NotificationType.campaign:
        return const StatusStyle(EcoColors.peach, Color(0xFF9A4B2A), Icons.campaign_rounded);
    }
  }
}
