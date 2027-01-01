import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_image.dart';
import '../cubit/scanner_cubit.dart';

class ScanProcessingScreen extends StatefulWidget {
  const ScanProcessingScreen({super.key});

  @override
  State<ScanProcessingScreen> createState() => _ScanProcessingScreenState();
}

class _ScanProcessingScreenState extends State<ScanProcessingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    // The outcome may already be known by the time this screen is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final status = context.read<ScannerCubit>().state.status;
      if (status == ScanStatus.result || status == ScanStatus.unidentified || status == ScanStatus.error) {
        context.pushReplacement(Routes.scanResult);
      }
    });
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  void _cancel() {
    context.read<ScannerCubit>().cancel();
    context.pushReplacement(Routes.scanPreview);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScannerCubit, ScannerState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == ScanStatus.result ||
            state.status == ScanStatus.unidentified ||
            state.status == ScanStatus.error) {
          context.pushReplacement(Routes.scanResult);
        }
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _cancel();
        },
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EcoSpacing.screenPadding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: double.infinity),
                  BlocBuilder<ScannerCubit, ScannerState>(
                    buildWhen: (a, b) => a.imagePath != b.imagePath,
                    builder: (context, state) => Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: EcoImage(source: state.imagePath, radius: EcoRadius.large, semanticLabel: 'Photo being identified'),
                        ),
                        // Sweeping scan line
                        SizedBox(
                          width: 240,
                          height: 240,
                          child: AnimatedBuilder(
                            animation: _sweep,
                            builder: (_, __) => Align(
                              alignment: Alignment(0, -1 + 2 * _sweep.value),
                              child: Container(
                                height: 4,
                                margin: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: EcoColors.lime,
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: const [BoxShadow(color: Color(0x88D4E8A7), blurRadius: 10)],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: EcoSpacing.l),
                  const SizedBox(width: 36, height: 36, child: CircularProgressIndicator(strokeWidth: 3.5)),
                  const SizedBox(height: EcoSpacing.m),
                  Semantics(liveRegion: true, child: Text('Identifying your item...', style: EcoText.section)),
                  const SizedBox(height: 6),
                  Text('This only takes a moment.', style: EcoText.bodySecondary),
                  const SizedBox(height: EcoSpacing.xl),
                  EcoOutlinedButton(label: 'Cancel', expanded: false, onPressed: _cancel),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
