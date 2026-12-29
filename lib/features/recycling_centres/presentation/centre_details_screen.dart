import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/external_links.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_map_view.dart';
import '../../../core/widgets/eco_states.dart';
import '../../waste_guide/cubit/waste_guide_cubit.dart';
import '../cubit/centres_cubit.dart';

class CentreDetailsScreen extends StatelessWidget {
  const CentreDetailsScreen({super.key, required this.centreId});

  final String centreId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CentresCubit>().state;
    final categories = context.watch<WasteGuideCubit>().state.categories;
    final entry = state.entryById(centreId);

    if (entry == null) {
      final loading = state.status == ViewStatus.initial || state.status == ViewStatus.loading;
      return Scaffold(
        appBar: const EcoAppBar(title: 'Recycling centre'),
        body: loading
            ? const EcoLoadingState(itemCount: 3)
            : EcoErrorState(
                title: 'Centre not found',
                message: 'This centre is not in your saved list. Try refreshing.',
                onRetry: () => context.read<CentresCubit>().load(),
              ),
      );
    }

    final c = entry.centre;
    final accepted = categories.where((cat) => c.accepts(cat.id)).toList();

    return Scaffold(
      appBar: const EcoAppBar(title: 'Recycling centre'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            SizedBox(
              height: 180,
              child: EcoMapView(
                centres: [c],
                refLat: state.refLat,
                refLng: state.refLng,
                selectedId: c.id,
                borderRadius: EcoRadius.large,
                showUser: false,
                interactive: false,
              ),
            ),
            const SizedBox(height: EcoSpacing.m),
            Text(c.name, style: EcoText.pageTitle),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.place_outlined, size: 18, color: EcoColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(child: Text(c.address, style: EcoText.bodySecondary)),
              ],
            ),
            if (entry.distanceKm != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.directions_walk_rounded, size: 18, color: EcoColors.textSecondary),
                const SizedBox(width: 6),
                Text('${EcoFormat.distance(entry.distanceKm!)} from ${state.referenceLabel}', style: EcoText.bodySecondary),
              ]),
            ],
            if (c.isDemo) ...[
              const SizedBox(height: EcoSpacing.m),
              const EcoDemoNotice(
                message: 'Demonstration facility. Address, hours and accepted items are sample data, not verified information.',
              ),
            ],
            const SizedBox(height: EcoSpacing.l),
            const EcoSectionHeader(title: 'Accepted waste'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in accepted)
                  Builder(builder: (context) {
                    final v = CategoryVisual.of(cat);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: v.background, borderRadius: BorderRadius.circular(999)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(v.icon, size: 16, color: v.foreground),
                          const SizedBox(width: 6),
                          Text(cat.name, style: EcoText.label),
                        ],
                      ),
                    );
                  }),
              ],
            ),
            const SizedBox(height: EcoSpacing.l),
            _InfoRow(icon: Icons.schedule_rounded, title: 'Opening hours', value: c.operatingHours),
            if (c.contactNumber != null) ...[
              const SizedBox(height: 12),
              _InfoRow(icon: Icons.call_outlined, title: 'Contact', value: c.contactNumber!),
            ],
            if (c.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              _InfoRow(icon: Icons.info_outline_rounded, title: 'About this centre', value: c.description),
            ],
            const SizedBox(height: 12),
            _InfoRow(icon: Icons.update_rounded, title: 'Last updated', value: EcoFormat.date(c.updatedAt)),
            const SizedBox(height: EcoSpacing.l),
            EcoButton(
              label: 'Get directions',
              icon: Icons.directions_rounded,
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final ok = await ExternalLinks.openDirections(c.latitude, c.longitude);
                if (!ok) {
                  EcoToast.showOn(messenger, 'No maps app could be opened. Check your connection or install a maps app.', isError: true);
                }
              },
            ),
            const SizedBox(height: 10),
            EcoOutlinedButton(
              label: 'Report incorrect information',
              icon: Icons.edit_location_alt_outlined,
              onPressed: () => context.push('${Routes.reportForm}?category=incorrect_centre_info'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return EcoCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: EcoColors.softGreen, borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, size: 20, color: EcoColors.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcoText.caption),
                const SizedBox(height: 2),
                Text(value, style: EcoText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
