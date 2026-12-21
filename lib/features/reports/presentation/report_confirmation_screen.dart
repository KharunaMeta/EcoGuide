import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_illustrations.dart';
import '../cubit/reports_cubit.dart';

class ReportConfirmationScreen extends StatelessWidget {
  const ReportConfirmationScreen({super.key, required this.reportId});

  final String reportId;

  @override
  Widget build(BuildContext context) {
    final report = context.watch<ReportsCubit>().state.byId(reportId);
    final reference = report?.reference ?? reportId;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EcoSpacing.screenPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.elasticOut,
                    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                    child: const EcoIllustration(EcoIllustrationType.success, size: 200, semanticLabel: 'Success'),
                  ),
                  const SizedBox(height: EcoSpacing.m),
                  Text('Thank you!', style: EcoText.display),
                  const SizedBox(height: EcoSpacing.s),
                  Text(
                    'Your report has been submitted for review.',
                    textAlign: TextAlign.center,
                    style: EcoText.body.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: EcoSpacing.m),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: EcoColors.cream, borderRadius: BorderRadius.circular(EcoRadius.card)),
                    child: Column(
                      children: [
                        Text('Reference number', style: EcoText.caption),
                        const SizedBox(height: 2),
                        SelectableText(reference, style: EcoText.section.copyWith(color: EcoColors.forest)),
                      ],
                    ),
                  ),
                  const SizedBox(height: EcoSpacing.s),
                  Text(
                    "We'll let you know when the status changes. You can follow it in My Reports.",
                    textAlign: TextAlign.center,
                    style: EcoText.bodySecondary,
                  ),
                  const SizedBox(height: EcoSpacing.l),
                  EcoButton(
                    label: 'View my reports',
                    icon: Icons.assignment_outlined,
                    onPressed: () {
                      context.go(Routes.home);
                      context.push(Routes.myReports);
                    },
                  ),
                  const SizedBox(height: 10),
                  EcoOutlinedButton(label: 'Return home', onPressed: () => context.go(Routes.home)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
