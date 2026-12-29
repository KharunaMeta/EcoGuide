import 'package:flutter/material.dart';

import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_common.dart';
import '../data/campaign_models.dart';

StatusStyle campaignPhaseStyle(CampaignPhase phase) => switch (phase) {
      CampaignPhase.ongoing => const StatusStyle(EcoColors.successTint, EcoColors.success, Icons.campaign_rounded),
      CampaignPhase.upcoming => const StatusStyle(EcoColors.warningTint, EcoColors.warning, Icons.event_rounded),
      CampaignPhase.ended => const StatusStyle(Color(0xFFE8E9E6), Color(0xFF55605A), Icons.event_busy_rounded),
    };

/// "Sat, 2 Jan · 8:00 AM – 1:00 PM", or both dates when it lasts several days.
String campaignDates(RecyclingCampaign c) {
  final start = '${EcoFormat.weekdayDate(c.startsAt)} · ${EcoFormat.time(c.startsAt)}';
  final sameDay = EcoFormat.dayOnly(c.startsAt) == EcoFormat.dayOnly(c.endsAt);
  return sameDay
      ? '$start – ${EcoFormat.time(c.endsAt)}'
      : '$start – ${EcoFormat.weekdayDate(c.endsAt)} · ${EcoFormat.time(c.endsAt)}';
}

class CampaignCard extends StatelessWidget {
  const CampaignCard({super.key, required this.campaign, required this.phase, required this.onTap, this.highlighted = false});

  final RecyclingCampaign campaign;
  final CampaignPhase phase;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final style = campaignPhaseStyle(phase);
    return EcoCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: highlighted ? EcoColors.peachOrange : EcoColors.border,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: EcoColors.peach, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.campaign_rounded, color: EcoColors.deepForest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EcoStatusIndicator(label: phase.label, style: style, compact: true),
                const SizedBox(height: 6),
                Text(campaign.title, style: EcoText.cardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(campaignDates(campaign), style: EcoText.caption),
                Text(campaign.locationName, style: EcoText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (campaign.isDemo)
                  Text('Sample campaign, not a real event',
                      style: EcoText.caption.copyWith(color: const Color(0xFF28506F), fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: EcoColors.textSecondary),
        ],
      ),
    );
  }
}
