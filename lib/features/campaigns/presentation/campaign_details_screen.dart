import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_map_view.dart';
import '../../../core/widgets/eco_states.dart';
import '../../waste_guide/cubit/waste_guide_cubit.dart';
import '../cubit/campaigns_cubit.dart';
import 'campaign_card.dart';

class CampaignDetailsScreen extends StatelessWidget {
  const CampaignDetailsScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CampaignsCubit>().state;
    final c = state.byId(campaignId);

    if (c == null) {
      return Scaffold(
        appBar: const EcoAppBar(title: 'Recycling campaign'),
        body: switch (state.status) {
          ViewStatus.initial || ViewStatus.loading => const EcoLoadingState(itemCount: 3),
          ViewStatus.error => EcoErrorState(
              message: state.errorMessage ?? 'We could not load this campaign.',
              onRetry: () => context.read<CampaignsCubit>().load(),
            ),
          // Opened from an old notification: the list only has current campaigns.
          _ => const EcoEmptyState(
              title: 'Campaign not available',
              message: 'This campaign has ended or was removed.',
            ),
        },
      );
    }

    final phase = state.phaseOf(c);
    final accepted = context
        .watch<WasteGuideCubit>()
        .state
        .categories
        .where((cat) => c.acceptedCategoryIds.contains(cat.id))
        .toList();

    Widget info(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: EcoColors.forest),
              const SizedBox(width: 8),
              Expanded(child: Text(text, style: EcoText.body)),
            ],
          ),
        );

    return Scaffold(
      appBar: const EcoAppBar(title: 'Recycling campaign'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            SizedBox(
              height: 200,
              child: EcoMapView(
                campaigns: [c],
                refLat: AppConfig.referenceLat,
                refLng: AppConfig.referenceLng,
                selectedCampaignId: c.id,
                borderRadius: EcoRadius.large,
                showUser: false,
                interactive: false,
              ),
            ),
            const SizedBox(height: EcoSpacing.m),
            Align(
              alignment: Alignment.centerLeft,
              child: EcoStatusIndicator(label: phase.label, style: campaignPhaseStyle(phase)),
            ),
            const SizedBox(height: 8),
            Text(c.title, style: EcoText.pageTitle),
            info(Icons.schedule_rounded, campaignDates(c)),
            info(Icons.place_outlined, c.locationName),
            if (c.organiser.isNotEmpty) info(Icons.groups_rounded, 'Organised by ${c.organiser}'),
            if (c.contactNumber != null) info(Icons.call_outlined, c.contactNumber!),
            if (c.isDemo) ...[
              const SizedBox(height: EcoSpacing.m),
              const EcoDemoNotice(message: 'Sample campaign for demonstration. This is not a real event.'),
            ],
            if (c.description.isNotEmpty) ...[
              const SizedBox(height: EcoSpacing.l),
              const EcoSectionHeader(title: 'About this campaign'),
              const SizedBox(height: 8),
              Text(c.description, style: EcoText.body),
            ],
            if (accepted.isNotEmpty) ...[
              const SizedBox(height: EcoSpacing.l),
              const EcoSectionHeader(title: 'What to bring'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in accepted)
                    EcoStatusIndicator(
                      label: cat.name,
                      style: StatusStyle(
                        CategoryVisual.of(cat).background,
                        CategoryVisual.of(cat).foreground,
                        CategoryVisual.of(cat).icon,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: EcoSpacing.l),
            EcoButton(
              label: 'Get directions',
              icon: Icons.directions_rounded,
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                if (!await ExternalLinks.openDirections(c.latitude, c.longitude)) {
                  EcoToast.showOn(messenger, 'No maps app could be opened. Check your connection or install a maps app.', isError: true);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
