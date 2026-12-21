import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/connectivity_cubit.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_common.dart';
import '../../../core/widgets/eco_image.dart';
import '../../../core/widgets/eco_states.dart';
import '../cubit/scanner_cubit.dart';

class ScanPreviewScreen extends StatelessWidget {
  const ScanPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScannerCubit, ScannerState>(
      builder: (context, state) {
        final online = context.watch<ConnectivityCubit>().state;
        final cubit = context.read<ScannerCubit>();
        final canIdentify = state.imageIsValid && online;

        return Scaffold(
          appBar: const EcoAppBar(title: 'Check your photo'),
          body: SafeArea(
            child: state.imagePath == null
                ? EcoEmptyState(
                    title: 'No photo selected',
                    message: 'Take a photo or choose one from your gallery to continue.',
                    actionLabel: 'Back to scanner',
                    onAction: () => context.go(Routes.scanner),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AspectRatio(
                          aspectRatio: 4 / 3,
                          child: EcoImage(
                            source: state.imagePath,
                            radius: EcoRadius.large,
                            semanticLabel: 'Photo of the item to identify',
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (state.validationMessage != null)
                          _Feedback(ok: false, message: state.validationMessage!)
                        else
                          const _Feedback(ok: true, message: 'Photo looks good. Make sure only one item is in the frame.'),
                        if (!online) ...[
                          const SizedBox(height: 12),
                          const EcoOfflineBanner(
                            message: "You're offline. Identifying an item needs a connection. You can still search the waste guide.",
                          ),
                        ],
                        const SizedBox(height: EcoSpacing.l),
                        EcoButton(
                          label: 'Identify item',
                          icon: Icons.auto_awesome_rounded,
                          onPressed: canIdentify
                              ? () {
                                  cubit.identify();
                                  context.pushReplacement(Routes.scanProcessing);
                                }
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: EcoOutlinedButton(
                                label: 'Retake',
                                icon: Icons.photo_camera_outlined,
                                onPressed: () async {
                                  await cubit.pick(camera: true);
                                  if (context.mounted && cubit.state.permissionMessage != null) {
                                    EcoToast.show(context, cubit.state.permissionMessage!, isError: true);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: EcoOutlinedButton(
                                label: 'Other photo',
                                icon: Icons.photo_library_outlined,
                                onPressed: () async {
                                  await cubit.pick(camera: false);
                                  if (context.mounted && cubit.state.permissionMessage != null) {
                                    EcoToast.show(context, cubit.state.permissionMessage!, isError: true);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.ok, required this.message});
  final bool ok;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ok ? EcoColors.successTint : EcoColors.errorTint,
        borderRadius: BorderRadius.circular(EcoRadius.chip),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              size: 20, color: ok ? EcoColors.success : EcoColors.error),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: EcoText.body.copyWith(fontSize: 14))),
        ],
      ),
    );
  }
}
