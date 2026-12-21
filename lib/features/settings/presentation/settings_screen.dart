import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/dependencies.dart';
import '../../../app/router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_common.dart';
import '../../authentication/cubit/auth_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SettingsCubit>().refreshCacheInfo();
    });
  }

  Future<void> _clearCache(BuildContext context) async {
    final ok = await EcoConfirmationDialog.show(
      context,
      title: 'Clear saved data?',
      message: 'This removes the waste guide and centre information saved on this device. You will need an internet connection to download it again.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (ok && context.mounted) {
      await context.read<SettingsCubit>().clearCache();
      if (context.mounted) EcoToast.show(context, 'Saved data cleared.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EcoAppBar(title: 'Settings'),
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, s) {
            final cubit = context.read<SettingsCubit>();
            return ListView(
              padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
              children: [
                const EcoSectionHeader(title: 'Notifications'),
                const SizedBox(height: 8),
                EcoCard(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: s.collectionReminders,
                        activeColor: EcoColors.forest,
                        title: Text('Collection reminders', style: EcoText.cardTitle),
                        onChanged: cubit.setCollectionReminders,
                      ),
                      const Divider(),
                      SwitchListTile(
                        value: s.reportUpdates,
                        activeColor: EcoColors.forest,
                        title: Text('Report status updates', style: EcoText.cardTitle),
                        onChanged: cubit.setReportUpdates,
                      ),
                      const Divider(),
                      SwitchListTile(
                        value: s.announcements,
                        activeColor: EcoColors.forest,
                        title: Text('Recycling announcements', style: EcoText.cardTitle),
                        onChanged: cubit.setAnnouncements,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: EcoSpacing.l),
                const EcoSectionHeader(title: 'Location'),
                const SizedBox(height: 8),
                EcoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('EcoGuide asks for your location only when you tap the location button on Nearby or in a report. It is used to show distances and attach a location to your report.',
                          style: EcoText.bodySecondary),
                      const SizedBox(height: 12),
                      EcoOutlinedButton(
                        label: 'Open app permissions',
                        icon: Icons.settings_applications_outlined,
                        onPressed: () => context.read<AppDependencies>().location.openSettings(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: EcoSpacing.l),
                const EcoSectionHeader(title: 'Offline data'),
                const SizedBox(height: 8),
                EcoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _KeyValue('Saved items', '${s.cacheEntries} data sets'),
                      const SizedBox(height: 6),
                      _KeyValue('Last synchronised', s.lastSync == null ? 'Not synchronised yet' : EcoFormat.dateTime(s.lastSync!)),
                      const SizedBox(height: 8),
                      Text('The waste guide and recycling centres are saved on this device so you can browse them offline.', style: EcoText.caption),
                      const SizedBox(height: 12),
                      EcoOutlinedButton(
                        label: 'Clear saved data',
                        icon: Icons.delete_sweep_outlined,
                        color: EcoColors.error,
                        onPressed: s.cacheEntries == 0 ? null : () => _clearCache(context),
                      ),
                    ],
                  ),
                ),
                if (AppConfig.useMockData) ...[
                  const SizedBox(height: EcoSpacing.l),
                  const EcoSectionHeader(title: 'Demonstration tools'),
                  const SizedBox(height: 8),
                  EcoCard(
                    color: EcoColors.infoTint,
                    borderColor: EcoColors.info.withValues(alpha: 0.4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: s.simulateOffline,
                          activeColor: EcoColors.forest,
                          title: Text('Simulate offline mode', style: EcoText.cardTitle),
                          subtitle: Text('Shows how the app behaves without a connection.', style: EcoText.caption),
                          onChanged: cubit.setSimulateOffline,
                        ),
                        const Divider(),
                        ListTile(
                          title: Text('Simulate expired session', style: EcoText.cardTitle),
                          subtitle: Text('Logs you out with a "session expired" message.', style: EcoText.caption),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.read<AuthCubit>().expireSession(),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: EcoSpacing.l),
                EcoCard(
                  onTap: () => context.push(Routes.about),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, color: EcoColors.forest),
                    const SizedBox(width: 12),
                    Expanded(child: Text('About EcoGuide', style: EcoText.cardTitle)),
                    const Icon(Icons.chevron_right_rounded, color: EcoColors.textSecondary),
                  ]),
                ),
                const SizedBox(height: 10),
                EcoCard(
                  onTap: () async {
                    final ok = await EcoConfirmationDialog.show(
                      context,
                      title: 'Log out?',
                      message: 'You can log back in any time.',
                      confirmLabel: 'Log out',
                      destructive: true,
                    );
                    if (ok && context.mounted) await context.read<AuthCubit>().logout();
                  },
                  child: Row(children: [
                    const Icon(Icons.logout_rounded, color: EcoColors.error),
                    const SizedBox(width: 12),
                    Text('Log out', style: EcoText.cardTitle.copyWith(color: EcoColors.error)),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.k, this.v);
  final String k;
  final String v;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(k, style: EcoText.bodySecondary)),
          Flexible(child: Text(v, style: EcoText.label, textAlign: TextAlign.right)),
        ],
      );
}
