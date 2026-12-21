import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_illustrations.dart';
import '../../../core/widgets/eco_states.dart';
import '../cubit/reports_cubit.dart';
import '../data/report_models.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EcoAppBar(
        title: 'My reports',
        actions: [
          IconButton(
            tooltip: 'New report',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => context.push(Routes.reportIntro),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<ReportsCubit, ReportsState>(
          builder: (context, state) {
            final cubit = context.read<ReportsCubit>();
            switch (state.status) {
              case ViewStatus.initial:
              case ViewStatus.loading:
                return const EcoLoadingState();
              case ViewStatus.error:
                return EcoErrorState(message: state.errorMessage ?? 'We could not load your reports.', onRetry: cubit.load);
              case ViewStatus.empty:
                return EcoEmptyState(
                  title: 'No reports yet',
                  message: 'When you report a waste issue, you can follow its progress here.',
                  illustration: EcoIllustrationType.report,
                  actionLabel: 'Report waste',
                  onAction: () => context.push(Routes.reportIntro),
                );
              case ViewStatus.success:
                break;
            }
            final items = state.filtered;
            return Column(
              children: [
                EcoChipRow(children: [
                  EcoFilterChip(label: 'All', selected: state.filter == null, onSelected: () => cubit.setFilter(null)),
                  for (final s in ReportStatus.values)
                    EcoFilterChip(label: s.label, selected: state.filter == s, onSelected: () => cubit.setFilter(s)),
                ]),
                const SizedBox(height: 8),
                Expanded(
                  child: items.isEmpty
                      ? EcoEmptyState(
                          title: 'Nothing here',
                          message: 'No reports have the status "${state.filter?.label}" yet.',
                          actionLabel: 'Show all',
                          onAction: () => cubit.setFilter(null),
                        )
                      : RefreshIndicator(
                          color: EcoColors.forest,
                          onRefresh: () => cubit.load(silent: true),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 8, EcoSpacing.screen, EcoSpacing.xl),
                            itemCount: items.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => EcoReportCard(
                              report: items[i],
                              onTap: () => context.push(Routes.report(items[i].id)),
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
