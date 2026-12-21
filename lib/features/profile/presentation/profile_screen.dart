import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../authentication/cubit/auth_cubit.dart';
import '../../dashboard/cubit/dashboard_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await EcoConfirmationDialog.show(
      context,
      title: 'Log out?',
      message: 'You can log back in any time. Saved waste guide data stays on this device.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (ok && context.mounted) {
      await context.read<AuthCubit>().logout(); // router redirects to Login
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    final data = context.select((DashboardCubit c) => c.state.data);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, EcoSpacing.m, EcoSpacing.screen, EcoSpacing.xl),
          children: [
            Text('Profile', style: EcoText.pageTitle),
            const SizedBox(height: EcoSpacing.m),
            Container(
              padding: const EdgeInsets.all(EcoSpacing.l),
              decoration: BoxDecoration(color: EcoColors.softGreen, borderRadius: BorderRadius.circular(EcoRadius.large)),
              child: Column(
                children: [
                  Semantics(
                    label: 'Profile picture placeholder',
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: EcoColors.forest,
                      child: Text(user?.initials ?? '?', style: EcoText.pageTitle.copyWith(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.fullName ?? 'Guest', style: EcoText.section.copyWith(fontSize: 21), textAlign: TextAlign.center),
                  const SizedBox(height: 2),
                  Text(user?.email ?? '', style: EcoText.bodySecondary.copyWith(color: EcoColors.textPrimary), textAlign: TextAlign.center),
                  if (data != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _Mini(value: data.itemsScanned, label: 'Scanned'),
                        _Mini(value: data.confirmedRecycling, label: 'Recycled'),
                        _Mini(value: data.reportsSubmitted, label: 'Reports'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: EcoSpacing.l),
            const EcoSectionHeader(title: 'My activity'),
            const SizedBox(height: 8),
            _Group(children: [
              _Tile(Icons.assignment_outlined, 'My reports', 'Track the status of your reports', () => context.push(Routes.myReports)),
              _Tile(Icons.center_focus_strong_outlined, 'Scan history', 'Items you have scanned', () => context.push('${Routes.history}?filter=scanned')),
              _Tile(Icons.recycling_rounded, 'Recycling history', 'Items you confirmed as recycled', () => context.push('${Routes.history}?filter=confirmed')),
              _Tile(Icons.event_available_outlined, 'Collection reminders', 'Schedules and personal reminders', () => context.push(Routes.reminders)),
            ]),
            const SizedBox(height: EcoSpacing.l),
            const EcoSectionHeader(title: 'Account & app'),
            const SizedBox(height: 8),
            _Group(children: [
              _Tile(Icons.person_outline_rounded, 'Edit profile', 'Name, email and location', () => context.push(Routes.editProfile)),
              _Tile(Icons.notifications_none_rounded, 'Notification settings', 'Choose which alerts you get', () => context.push(Routes.settings)),
              _Tile(Icons.settings_outlined, 'Settings', 'Offline data, permissions and more', () => context.push(Routes.settings)),
              _Tile(Icons.info_outline_rounded, 'About EcoGuide', 'Version, purpose and data notes', () => context.push(Routes.about)),
            ]),
            const SizedBox(height: EcoSpacing.l),
            EcoCard(
              onTap: () => _logout(context),
              semanticLabel: 'Log out',
              child: Row(
                children: [
                  const Icon(Icons.logout_rounded, color: EcoColors.error),
                  const SizedBox(width: 12),
                  Text('Log out', style: EcoText.cardTitle.copyWith(color: EcoColors.error)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: EcoText.pageTitle.copyWith(fontSize: 22, color: EcoColors.forest)),
          Text(label, style: EcoText.caption.copyWith(color: EcoColors.textPrimary)),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(EcoRadius.card),
        side: const BorderSide(color: EcoColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const Divider(indent: 68),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.title, this.subtitle, this.onTap);
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: EcoColors.cream, borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: EcoColors.forest, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: EcoText.cardTitle.copyWith(fontSize: 15)),
                    Text(subtitle, style: EcoText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: EcoColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
