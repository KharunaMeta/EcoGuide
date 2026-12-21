import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/dependencies.dart';
import '../../../app/router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/theme/eco_assets.dart';
import '../../../core/widgets/eco_art.dart';
import '../../authentication/cubit/auth_cubit.dart';

/// Brand intro. Restores the saved session in parallel, then routes to
/// onboarding, login or home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _fade =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final auth = context.read<AuthCubit>();
    final seen = context.read<AppDependencies>().prefs.onboardingSeen;
    await Future.wait([
      auth.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
    if (!mounted) return;
    if (auth.state.status == AuthStatus.authenticated) {
      context.go(Routes.home);
    } else {
      context.go(seen ? Routes.login : Routes.onboarding);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcoColors.pistachio,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF9ADCF2), Color(0xFFDDF3E2), EcoColors.pistachio],
            stops: [0, .55, 1],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: Center(
              child: Padding(
                padding: EcoSpacing.screenPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Sprout(SproutPose.wave, height: 250, semanticLabel: 'Sprout the kitten waves hello'),
                    const SizedBox(height: EcoSpacing.m),
                    Text(
                      AppConfig.appName,
                      style: EcoText.display.copyWith(fontSize: 44, color: EcoColors.meadow),
                    ),
                    const SizedBox(height: EcoSpacing.s),
                    Text(
                      AppConfig.tagline,
                      textAlign: TextAlign.center,
                      style: EcoText.body.copyWith(color: EcoColors.deepForest),
                    ),
                    const SizedBox(height: EcoSpacing.xl),
                    const SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(strokeWidth: 4, color: EcoColors.meadow),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
