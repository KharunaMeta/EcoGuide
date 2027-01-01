import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/network/connectivity_cubit.dart';
import '../core/storage/prefs_store.dart';
import '../core/theme/eco_theme.dart';
import '../features/authentication/cubit/auth_cubit.dart';
import '../features/campaigns/cubit/campaigns_cubit.dart';
import '../features/dashboard/cubit/dashboard_cubit.dart';
import '../features/history/cubit/history_cubit.dart';
import '../features/notifications/cubit/notifications_cubit.dart';
import '../features/notifications/data/notification_models.dart';
import '../features/recycling_centres/cubit/centres_cubit.dart';
import '../features/reminders/cubit/reminders_cubit.dart';
import '../features/reports/cubit/reports_cubit.dart';
import '../features/scanner/cubit/scanner_cubit.dart';
import '../features/settings/cubit/settings_cubit.dart';
import '../features/waste_guide/cubit/waste_guide_cubit.dart';
import 'dependencies.dart';
import 'router.dart';

class EcoGuideApp extends StatefulWidget {
  const EcoGuideApp({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<EcoGuideApp> createState() => _EcoGuideAppState();
}

class _EcoGuideAppState extends State<EcoGuideApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();

  late final AuthCubit _auth = AuthCubit(widget.deps.auth);
  late final GoRouter _router = buildRouter(_auth);
  StreamSubscription<AppNotification>? _incomingSub;

  @override
  void initState() {
    super.initState();
    // HTTP 401 from the real API -> log out with a "session expired" notice.
    widget.deps.api?.onSessionExpired = _auth.expireSession;
    _incomingSub = widget.deps.notifications.incoming.listen(_showIncoming);
    widget.deps.push?.onOpened = (type, id) => _router.push(
          type == NotificationType.campaign.apiValue && id != null ? Routes.campaign(id) : Routes.notifications,
        );
  }

  /// In-app toast for notifications that arrive while the app is open.
  /// A Firebase push received while the app is open also ends up here.
  void _showIncoming(AppNotification n) {
    final prefs = widget.deps.prefs;
    final allowed = switch (n.type) {
      NotificationType.collectionReminder => prefs.flag(PrefsStore.prefCollectionReminders),
      NotificationType.reportUpdate => prefs.flag(PrefsStore.prefReportUpdates),
      NotificationType.announcement || NotificationType.campaign => prefs.flag(PrefsStore.prefAnnouncements),
    };
    if (!allowed) return;
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n.title, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
            Text(n.message, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () => _router.push(
            n.type == NotificationType.campaign && n.relatedEntityId != null
                ? Routes.campaign(n.relatedEntityId!)
                : Routes.notifications,
          ),
        ),
        duration: const Duration(seconds: 6),
        persist: false, // otherwise a pop-up with a button never closes by itself
      ),
    );
  }

  @override
  void dispose() {
    _incomingSub?.cancel();
    _auth.close();
    widget.deps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.deps;
    return RepositoryProvider<AppDependencies>.value(
      value: d,
      child: MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: _auth),
        BlocProvider(create: (_) => ConnectivityCubit(d.network)),
        BlocProvider(create: (_) => DashboardCubit(d.dashboard, d.events)),
        BlocProvider(create: (_) => WasteGuideCubit(d.wasteGuide, d.prefs)),
        BlocProvider(create: (_) => CentresCubit(d.centres, d.location)),
        BlocProvider(create: (_) => CampaignsCubit(d.campaigns)),
        BlocProvider(create: (_) => ScannerCubit(d.scanner, d.images, d.history, d.permissions)),
        BlocProvider(create: (_) => ReportsCubit(d.reports, d.events)),
        BlocProvider(create: (_) => NotificationsCubit(d.notifications, d.events)),
        BlocProvider(create: (_) => RemindersCubit(d.reminders, d.events)),
        BlocProvider(create: (_) => HistoryCubit(d.history, d.events)),
        BlocProvider(create: (_) => SettingsCubit(d.prefs, d.cache, d.network)..load()),
      ],
      child: _SessionDataLoader(
        child: MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: buildEcoTheme(),
          routerConfig: _router,
          scaffoldMessengerKey: _messengerKey,
          builder: (context, child) {
            // Allow system text scaling but keep layouts from breaking.
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: 1.4)),
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
      ),
    );
  }
}

/// Loads user-scoped data after login and clears it after logout. While the
/// app is open it also refreshes campaigns and notifications regularly, so
/// users hear about a campaign without restarting the app.
class _SessionDataLoader extends StatefulWidget {
  const _SessionDataLoader({required this.child});
  final Widget child;

  @override
  State<_SessionDataLoader> createState() => _SessionDataLoaderState();
}

class _SessionDataLoaderState extends State<_SessionDataLoader> {
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _startTimer();
    // No polling in the background; catch up when the user comes back.
    _lifecycle = AppLifecycleListener(
      onHide: () => _timer?.cancel(),
      onShow: () {
        _refresh();
        _startTimer();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(AppConfig.refreshInterval, (_) => _refresh());
  }

  void _refresh() {
    if (context.read<AuthCubit>().state.status != AuthStatus.authenticated) return;
    context.read<CampaignsCubit>().load();
    context.read<NotificationsCubit>().load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.read<DashboardCubit>().load();
          context.read<WasteGuideCubit>().load();
          context.read<CentresCubit>().load();
          context.read<CampaignsCubit>().load();
          context.read<ReportsCubit>().load();
          context.read<NotificationsCubit>().load();
          context.read<RemindersCubit>().load();
          context.read<HistoryCubit>().load();
          context.read<SettingsCubit>().refreshCacheInfo();
          context.read<AppDependencies>().push?.register();
        } else if (state.status == AuthStatus.unauthenticated) {
          context.read<DashboardCubit>().reset();
          context.read<ReportsCubit>().reset();
          context.read<NotificationsCubit>().reset();
          context.read<RemindersCubit>().reset();
          context.read<HistoryCubit>().reset();
          context.read<ScannerCubit>().reset();
          context.read<AppDependencies>().push?.unregister();
        }
      },
      child: widget.child,
    );
  }
}
