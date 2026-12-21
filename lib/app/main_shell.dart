import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/network/connectivity_cubit.dart';
import '../core/theme/eco_tokens.dart';
import '../core/widgets/eco_bottom_navigation.dart';
import '../core/widgets/eco_states.dart';
import 'router.dart';

/// Hosts the four tab branches plus the centre "Scan" action.
///
/// Nav indices: 0 Home · 1 Guide · 2 Scan (action) · 3 Nearby · 4 Profile.
/// Branch indices: 0 Home · 1 Guide · 2 Nearby · 3 Profile.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  int get _navIndex => shell.currentIndex < 2 ? shell.currentIndex : shell.currentIndex + 1;

  void _onTap(BuildContext context, int navIndex) {
    if (navIndex == 2) {
      context.push(Routes.scanner);
      return;
    }
    final branch = navIndex < 2 ? navIndex : navIndex - 1;
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          BlocBuilder<ConnectivityCubit, bool>(
            builder: (context, online) => online
                ? const SizedBox.shrink()
                : SafeArea(
                    bottom: false,
                    child: const Padding(
                      padding: EdgeInsets.fromLTRB(EcoSpacing.screen, 8, EcoSpacing.screen, 0),
                      child: EcoOfflineBanner(),
                    ),
                  ),
          ),
          Expanded(child: shell),
        ],
      ),
      bottomNavigationBar: EcoBottomNavigation(currentIndex: _navIndex, onTap: (i) => _onTap(context, i)),
    );
  }
}
