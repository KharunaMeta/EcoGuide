import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/eco_colors.dart';
import '../../../core/theme/eco_tokens.dart';
import '../../../core/utils/data_result.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/eco_app_bar.dart';
import '../../../core/widgets/eco_buttons.dart';
import '../../../core/widgets/eco_cards.dart';
import '../../../core/widgets/eco_states.dart';
import '../cubit/notifications_cubit.dart';
import '../data/notification_models.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _open(BuildContext context, AppNotification n) {
    if (!n.isRead) context.read<NotificationsCubit>().markRead(n.id);
    switch (n.type) {
      case NotificationType.reportUpdate:
        if (n.relatedEntityId != null) context.push(Routes.report(n.relatedEntityId!));
      case NotificationType.collectionReminder:
        context.push(Routes.reminders);
      case NotificationType.campaign:
        if (n.relatedEntityId != null) context.push(Routes.campaign(n.relatedEntityId!));
      case NotificationType.announcement:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EcoAppBar(
        title: 'Notifications',
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) => EcoTextButton(
              label: 'Mark all read',
              onPressed: state.unreadCount == 0 ? null : () => context.read<NotificationsCubit>().markAllRead(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            final cubit = context.read<NotificationsCubit>();
            switch (state.status) {
              case ViewStatus.initial:
              case ViewStatus.loading:
                return const EcoLoadingState();
              case ViewStatus.error:
                return EcoErrorState(message: state.errorMessage ?? 'We could not load notifications.', onRetry: cubit.load);
              case ViewStatus.empty:
                return const EcoEmptyState(
                  title: "You're all caught up",
                  message: 'Campaigns, collection reminders and report updates will show up here.',
                );
              case ViewStatus.success:
                break;
            }

            // Group by date (items arrive newest first).
            final groups = <String, List<AppNotification>>{};
            for (final n in state.items) {
              groups.putIfAbsent(EcoFormat.pastGroup(n.createdAt), () => []).add(n);
            }
            final children = <Widget>[];
            groups.forEach((label, list) {
              children.add(Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Text(label, style: EcoText.section.copyWith(fontSize: 16, color: EcoColors.textSecondary)),
              ));
              for (final n in list) {
                children.add(Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EcoNotificationTile(notification: n, onTap: () => _open(context, n)),
                ));
              }
            });

            return RefreshIndicator(
              color: EcoColors.forest,
              onRefresh: () => cubit.load(silent: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(EcoSpacing.screen, 0, EcoSpacing.screen, EcoSpacing.xl),
                children: children,
              ),
            );
          },
        ),
      ),
    );
  }
}
