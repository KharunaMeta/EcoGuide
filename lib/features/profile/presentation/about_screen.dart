import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_illustrations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EcoAppBar(title: 'About EcoGuide'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            const Center(child: EcoLogo(size: 84)),
            const SizedBox(height: 14),
            Text(AppConfig.appName, style: EcoText.display, textAlign: TextAlign.center),
            Text('Version ${AppConfig.version}', style: EcoText.caption, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(AppConfig.tagline, style: EcoText.body.copyWith(color: EcoColors.primary, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            const SizedBox(height: EcoSpacing.l),
            const EcoSectionHeader(title: 'What EcoGuide does'),
            const SizedBox(height: 8),
            EcoCard(
              child: Text(
                'EcoGuide helps people in Sibu, Sarawak identify waste, understand how to dispose of it, find suitable recycling centres and report local waste issues. Identify, understand, locate, dispose responsibly.',
                style: EcoText.body,
              ),
            ),
            const SizedBox(height: EcoSpacing.m),
            const EcoSectionHeader(title: 'About the information'),
            const SizedBox(height: 8),
            EcoCard(
              child: Text(
                AppConfig.useMockData
                    ? 'This build runs in demonstration mode. Disposal guidance, centre locations, opening hours, collection schedules, sign-in and AI results are illustrative samples and have not been verified against local practices.'
                    : 'Information is provided by the EcoGuide service (${AppConfig.apiBaseUrl}). Always check local requirements before disposing of hazardous or electronic waste.',
                style: EcoText.body,
              ),
            ),
            const SizedBox(height: EcoSpacing.m),
            const EcoSectionHeader(title: 'Build info'),
            const SizedBox(height: 8),
            EcoCard(
              child: Column(
                children: [
                  _Row('Mode', AppConfig.useMockData ? 'Demonstration (mock data)' : 'Live API'),
                  if (!AppConfig.useMockData) _Row('API', AppConfig.apiBaseUrl),
                  _Row('Maps', 'Demo map preview'),
                ],
              ),
            ),
            const SizedBox(height: EcoSpacing.l),
            const Center(child: EcoIllustration(EcoIllustrationType.bins, size: 120)),
            const SizedBox(height: 8),
            Text('Made for a university Mobile Application Development assignment.', style: EcoText.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(k, style: EcoText.bodySecondary)),
            Flexible(child: Text(v, style: EcoText.label, textAlign: TextAlign.right)),
          ],
        ),
      );
}
