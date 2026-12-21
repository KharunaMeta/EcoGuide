import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/dependencies.dart';
import '../../../app/router.dart';
import '../../../core/theme/eco_assets.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_buttons.dart';

class _Page {
  const _Page(this.title, this.body, this.scene, this.label);
  final String title;
  final String body;
  final String scene;
  final String label;
}

/// Three illustrated welcome scenes starring Sprout.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _Page(
      'Hi, I\'m Sprout!',
      'Let\'s learn what goes in each bin and make everyday recycling simple and fun.',
      EcoAssets.onboardingWelcome,
      'Sprout the orange kitten waves hello beside a recycling bin on a sunny road',
    ),
    _Page(
      'Not sure? Just scan!',
      'Snap a photo of an item and I\'ll help you work out how to dispose of it.',
      EcoAssets.onboardingScan,
      'Sprout holds a magnifying glass over a plastic bottle, a can and a cardboard box',
    ),
    _Page(
      'Find a greener way',
      'Discover nearby recycling centres and make responsible disposal part of your day.',
      EcoAssets.onboardingFind,
      'Sprout reads a treasure map while a recycling station waits at the end of a winding road',
    ),
  ];

  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  Future<void> _finish() async {
    await context.read<AppDependencies>().prefs.setOnboardingSeen();
    if (!mounted) return;
    context.go(Routes.login);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: EcoColors.pistachio,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            color: EcoColors.vanilla,
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: _pages.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (_, i) => _PageBody(page: _pages[i]),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _pages.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: i == _index ? 30 : 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: i == _index ? EcoColors.meadow : EcoColors.pistachio,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          EcoSpacing.screen + 4, 0, EcoSpacing.screen + 4, MediaQuery.of(context).padding.bottom + 16),
                      child: EcoButton(
                        label: _isLast ? "Let's go!" : 'Next',
                        onPressed: _next,
                      ),
                    ),
                  ],
                ),
                if (!_isLast)
                  Positioned(
                    top: top + 10,
                    right: 14,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: const StadiumBorder(side: BorderSide(color: EcoColors.border, width: 2)),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: _finish,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: Text('Skip', style: EcoText.label.copyWith(color: EcoColors.textSecondary)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});
  final _Page page;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 11,
          child: Semantics(
            image: true,
            label: page.label,
            child: ExcludeSemantics(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(44)),
                  boxShadow: const [BoxShadow(color: EcoColors.cardLip, offset: Offset(0, 6))],
                ),
                clipBehavior: Clip.antiAlias,
                width: double.infinity,
                child: Image.asset(
                  page.scene,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) => const ColoredBox(color: EcoColors.pistachio),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen + 8, 20, EcoSpacing.screen + 8, 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(page.title, textAlign: TextAlign.center, style: EcoText.display.copyWith(fontSize: 30)),
                    const SizedBox(height: 10),
                    Text(page.body,
                        textAlign: TextAlign.center,
                        style: EcoText.bodySecondary.copyWith(fontSize: 16.5, height: 1.45)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
