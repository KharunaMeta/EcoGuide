import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/network/connectivity_cubit.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_common.dart';
import '../../waste_guide/cubit/waste_guide_cubit.dart';
import '../cubit/scanner_cubit.dart';

/// Scanner entry. The photo itself is taken by the system camera (image_picker),
/// which keeps permission handling and flash control in the OS camera app.
/// To embed a live preview later, swap the viewfinder for the `camera` package.
class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  Future<void> _pick(BuildContext context, {required bool camera}) async {
    final ok = await context.read<ScannerCubit>().pick(camera: camera);
    if (ok && context.mounted) context.push(Routes.scanPreview);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcoColors.forest,
      body: SafeArea(
        child: BlocBuilder<ConnectivityCubit, bool>(
          builder: (context, online) {
            return BlocBuilder<ScannerCubit, ScannerState>(
              builder: (context, state) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                            onPressed: () => context.canPop() ? context.pop() : context.go(Routes.home),
                          ),
                          Expanded(
                            child: Text('Scan an item', style: EcoText.section.copyWith(color: Colors.white)),
                          ),
                          IconButton(
                            tooltip: 'Flash',
                            icon: const Icon(Icons.flash_auto_rounded, color: Colors.white),
                            onPressed: () => EcoToast.show(
                              context,
                              'Flash is available in your device camera screen after you tap the shutter.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(builder: (context, box) {
                        final side = (box.maxWidth - 64).clamp(180.0, box.maxHeight - 24);
                        return Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: side,
                                  height: side,
                                  child: CustomPaint(
                                    painter: _FramePainter(),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.recycling_rounded, size: side * 0.28, color: EcoColors.sage),
                                          const SizedBox(height: 8),
                                          Text('Viewfinder', style: EcoText.caption.copyWith(color: EcoColors.sage)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Place one waste item inside the frame.',
                                  textAlign: TextAlign.center,
                                  style: EcoText.body.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Good light and a plain background help.',
                                  textAlign: TextAlign.center,
                                  style: EcoText.caption.copyWith(color: EcoColors.softGreen),
                                ),
                                if (!online) ...[
                                  const SizedBox(height: 16),
                                  _Notice(
                                    icon: Icons.wifi_off_rounded,
                                    message:
                                        "You're offline. Item identification needs an internet connection, so scanning is turned off. You can still search the waste guide.",
                                    actionLabel: 'Search the guide',
                                    onAction: () {
                                      context.read<WasteGuideCubit>().requestSearchFocus();
                                      context.go(Routes.guide);
                                    },
                                  ),
                                ],
                                if (state.permissionMessage != null) ...[
                                  const SizedBox(height: 16),
                                  _Notice(
                                    icon: Icons.no_photography_rounded,
                                    message: state.permissionMessage!,
                                    actionLabel: state.permissionPermanent ? 'Open settings' : null,
                                    onAction: state.permissionPermanent ? () => context.read<ScannerCubit>().openAppSettings() : null,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _RoundAction(
                            icon: Icons.photo_library_rounded,
                            label: 'Gallery',
                            onTap: online ? () => _pick(context, camera: false) : null,
                          ),
                          Semantics(
                            button: true,
                            enabled: online,
                            label: 'Take a photo',
                            child: GestureDetector(
                              onTap: online ? () => _pick(context, camera: true) : null,
                              child: Container(
                                width: 78,
                                height: 78,
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: online ? EcoColors.lime : EcoColors.sage, width: 4),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: online ? Colors.white : EcoColors.sage,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.photo_camera_rounded, color: EcoColors.forest, size: 30),
                                ),
                              ),
                            ),
                          ),
                          _RoundAction(
                            icon: Icons.search_rounded,
                            label: 'Guide',
                            onTap: () {
                              context.read<WasteGuideCubit>().requestSearchFocus();
                              context.go(Routes.guide);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: SizedBox(
          width: 64,
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: enabled ? 0.16 : 0.07),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: enabled ? Colors.white : EcoColors.sage),
              ),
              const SizedBox(height: 4),
              Text(label, style: EcoText.caption.copyWith(color: enabled ? Colors.white : EcoColors.sage)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(EcoRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: EcoColors.warning, size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(message, style: EcoText.body.copyWith(fontSize: 13.5))),
            ],
          ),
          if (actionLabel != null)
            Align(alignment: Alignment.centerRight, child: EcoTextButton(label: actionLabel!, onPressed: onAction)),
        ],
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(32));
    canvas.drawRRect(bg, Paint()..color = Colors.white.withValues(alpha: 0.08));

    final p = Paint()
      ..color = EcoColors.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final l = size.width * 0.16;
    const r = 32.0;
    final w = size.width, h = size.height;
    canvas.drawPath(Path()..moveTo(0, l + r)..lineTo(0, r)..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))..lineTo(l + r, 0), p);
    canvas.drawPath(Path()..moveTo(w - l - r, 0)..lineTo(w - r, 0)..arcToPoint(Offset(w, r), radius: const Radius.circular(r))..lineTo(w, l + r), p);
    canvas.drawPath(Path()..moveTo(0, h - l - r)..lineTo(0, h - r)..arcToPoint(Offset(r, h), radius: const Radius.circular(r), clockwise: false)..lineTo(l + r, h), p);
    canvas.drawPath(Path()..moveTo(w - l - r, h)..lineTo(w - r, h)..arcToPoint(Offset(w, h - r), radius: const Radius.circular(r), clockwise: false)..lineTo(w, h - l - r), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
