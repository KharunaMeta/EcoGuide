import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_visuals.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../core/widgets/eco_states.dart';
import '../cubit/reports_cubit.dart';
import '../data/report_models.dart';

class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({super.key, required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReportsCubit>().state;
    final report = state.byId(reportId);
    if (report == null) {
      final loading = state.status == ViewStatus.initial || state.status == ViewStatus.loading;
      return Scaffold(
        appBar: const EcoAppBar(title: 'Report details'),
        body: loading
            ? const EcoLoadingState(itemCount: 3)
            : EcoErrorState(
                title: 'Report not found',
                message: 'We could not find this report. Pull to refresh on My reports and try again.',
                onRetry: () => context.read<ReportsCubit>().load(),
              ),
      );
    }

    return Scaffold(
      appBar: const EcoAppBar(title: 'Report details'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            if (report.imageUrl != null && report.imageUrl!.isNotEmpty)
              AspectRatio(
                aspectRatio: 16 / 10,
                child: EcoImage(source: report.imageUrl, radius: EcoRadius.large, semanticLabel: 'Report photo'),
              ),
            if (report.imageUrl != null && report.imageUrl!.isNotEmpty) const SizedBox(height: EcoSpacing.m),
            Row(
              children: [
                Expanded(child: Text(report.category.label, style: EcoText.pageTitle.copyWith(fontSize: 22))),
                const SizedBox(width: 8),
                EcoStatusIndicator(label: report.status.label, style: StatusStyles.report(report.status)),
              ],
            ),
            const SizedBox(height: 4),
            Text(report.reference, style: EcoText.caption),
            const SizedBox(height: EcoSpacing.m),
            _Field(icon: Icons.notes_rounded, title: 'Description', value: report.description),
            const SizedBox(height: 10),
            _Field(
              icon: Icons.place_outlined,
              title: 'Location',
              value: report.latitude != null
                  ? '${report.locationDescription}\n(${report.latitude!.toStringAsFixed(4)}, ${report.longitude!.toStringAsFixed(4)})'
                  : report.locationDescription,
            ),
            const SizedBox(height: 10),
            _Field(icon: Icons.event_outlined, title: 'Submitted', value: EcoFormat.dateTime(report.createdAt)),
            if (report.adminResponse != null) ...[
              const SizedBox(height: EcoSpacing.m),
              EcoCard(
                color: EcoColors.softGreen.withValues(alpha: 0.5),
                borderColor: EcoColors.sage,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.support_agent_rounded, color: EcoColors.forest),
                      const SizedBox(width: 8),
                      Text('Administrator response', style: EcoText.cardTitle),
                    ]),
                    const SizedBox(height: 6),
                    Text(report.adminResponse!, style: EcoText.body),
                  ],
                ),
              ),
            ],
            const SizedBox(height: EcoSpacing.l),
            const EcoSectionHeader(title: 'Status timeline'),
            const SizedBox(height: 10),
            _Timeline(report: report),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.icon, required this.title, required this.value});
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
          Icon(icon, size: 20, color: EcoColors.primary),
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

class _Timeline extends StatelessWidget {
  const _Timeline({required this.report});
  final WasteReport report;

  @override
  Widget build(BuildContext context) {
    final s = report.status;
    final reviewDone = s != ReportStatus.submitted;
    final decided = s == ReportStatus.approved || s == ReportStatus.rejected;
    final steps = <_Step>[
      _Step('Submitted', EcoFormat.dateTime(report.createdAt), done: true),
      _Step('Under review', reviewDone ? 'An administrator is looking at it' : 'Waiting for a reviewer', done: reviewDone),
      _Step(
        s == ReportStatus.rejected ? 'Rejected' : 'Approved',
        decided ? EcoFormat.dateTime(report.updatedAt) : 'Decision pending',
        done: decided,
        negative: s == ReportStatus.rejected,
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: steps[i].done
                              ? (steps[i].negative ? EcoColors.error : EcoColors.forest)
                              : EcoColors.border,
                        ),
                        child: Icon(
                          steps[i].done ? (steps[i].negative ? Icons.close_rounded : Icons.check_rounded) : Icons.more_horiz_rounded,
                          size: 15,
                          color: steps[i].done ? Colors.white : EcoColors.textSecondary,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(child: Container(width: 2, color: steps[i + 1].done ? EcoColors.forest : EcoColors.border)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].title,
                            style: EcoText.cardTitle.copyWith(color: steps[i].done ? EcoColors.textPrimary : EcoColors.textSecondary)),
                        Text(steps[i].subtitle, style: EcoText.caption),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Step {
  const _Step(this.title, this.subtitle, {required this.done, this.negative = false});
  final String title;
  final String subtitle;
  final bool done;
  final bool negative;
}
