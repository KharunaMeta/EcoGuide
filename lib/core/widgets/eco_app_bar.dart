import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/eco_colors.dart';
import '../theme/eco_tokens.dart';

class EcoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EcoAppBar({super.key, required this.title, this.actions, this.showBack = true, this.onBack});

  final String title;
  final List<Widget>? actions;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: kToolbarHeight + 4,
      leadingWidth: 64,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(side: BorderSide(color: EcoColors.border, width: 2)),
                  child: IconButton(
                    tooltip: 'Back',
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    icon: const Icon(Icons.arrow_back_rounded, color: EcoColors.meadow),
                    onPressed: onBack ??
                        () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                  ),
                ),
              ),
            )
          : null,
      title: Text(title, style: EcoText.section),
      actions: [...?actions, const SizedBox(width: 8)],
    );
  }
}
