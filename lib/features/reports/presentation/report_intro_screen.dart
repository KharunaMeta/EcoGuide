import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_illustrations.dart';
import '../data/report_models.dart';

class ReportIntroScreen extends StatelessWidget {
  const ReportIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EcoAppBar(
        title: 'Report waste',
        actions: [
          EcoTextButton(label: 'My reports', onPressed: () => context.push(Routes.myReports)),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            Container(
              padding: const EdgeInsets.all(EcoSpacing.l),
              decoration: BoxDecoration(color: EcoColors.peach.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(EcoRadius.large)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Help keep our community clean.', style: EcoText.section.copyWith(fontSize: 21)),
                        const SizedBox(height: 8),
                        Text(
                          'Spotted something that does not look right? Send a report and an EcoGuide administrator will review it.',
                          style: EcoText.bodySecondary.copyWith(color: EcoColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const ExcludeSemantics(child: EcoIllustration(EcoIllustrationType.report, size: 92)),
                ],
              ),
            ),
            const SizedBox(height: EcoSpacing.l),
            const EcoSectionHeader(title: 'What would you like to report?'),
            const SizedBox(height: 10),
            for (final c in ReportCategory.values) ...[
              EcoCard(
                onTap: () => context.push('${Routes.reportForm}?category=${c.apiValue}'),
                semanticLabel: '${c.label}. ${c.description}',
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: EcoColors.softGreen, borderRadius: BorderRadius.circular(15)),
                      child: Icon(c.icon, color: EcoColors.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.label, style: EcoText.cardTitle),
                          const SizedBox(height: 2),
                          Text(c.description, style: EcoText.caption),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: EcoColors.textSecondary),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            Text(
              'Reports are reviewed by EcoGuide administrators. They are not sent directly to a council or other authority.',
              style: EcoText.caption,
            ),
          ],
        ),
      ),
    );
  }
}
