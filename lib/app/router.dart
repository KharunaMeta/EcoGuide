import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/cubit/auth_cubit.dart';
import '../features/authentication/presentation/login_screen.dart';
import '../features/authentication/presentation/register_screen.dart';
import '../features/campaigns/presentation/campaign_details_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/profile/presentation/about_screen.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/recycling_centres/presentation/centre_details_screen.dart';
import '../features/recycling_centres/presentation/nearby_screen.dart';
import '../features/reminders/presentation/reminders_screen.dart';
import '../features/reports/presentation/my_reports_screen.dart';
import '../features/reports/presentation/report_confirmation_screen.dart';
import '../features/reports/presentation/report_details_screen.dart';
import '../features/reports/presentation/report_form_screen.dart';
import '../features/reports/presentation/report_intro_screen.dart';
import '../features/scanner/presentation/scan_processing_screen.dart';
import '../features/scanner/presentation/scan_preview_screen.dart';
import '../features/scanner/presentation/scan_result_screen.dart';
import '../features/scanner/presentation/scanner_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/waste_guide/presentation/waste_guide_screen.dart';
import '../features/waste_guide/presentation/waste_item_details_screen.dart';
import 'main_shell.dart';

/// Re-runs the router redirect whenever a stream emits.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class Routes {
  Routes._();
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const guide = '/guide';
  static const nearby = '/nearby';
  static const profile = '/profile';
  static const scanner = '/scanner';
  static const scanPreview = '/scanner/preview';
  static const scanProcessing = '/scanner/processing';
  static const scanResult = '/scanner/result';
  static const notifications = '/notifications';
  static const reminders = '/reminders';
  static const history = '/history';
  static const settings = '/settings';
  static const editProfile = '/profile/edit';
  static const about = '/about';
  static const reportIntro = '/report';
  static const reportForm = '/report/new';
  static const myReports = '/reports';
  static String wasteItem(String id) => '/waste-item/$id';
  static String centre(String id) => '/centre/$id';
  static String campaign(String id) => '/campaign/$id';
  static String report(String id) => '/reports/$id';
  static String reportConfirmation(String id) => '/report/done/$id';
}

const _publicPaths = {Routes.splash, Routes.onboarding, Routes.login, Routes.register};

GoRouter buildRouter(AuthCubit auth) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: GoRouterRefreshStream(auth.stream),
    redirect: (context, state) {
      final status = auth.state.status;
      final path = state.uri.path;
      if (status == AuthStatus.unknown) return path == Routes.splash ? null : Routes.splash;
      if (status == AuthStatus.unauthenticated) {
        return _publicPaths.contains(path) ? null : Routes.login;
      }
      // authenticated
      if (path == Routes.login || path == Routes.register || path == Routes.onboarding) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, __) => const RegisterScreen()),

      // Five-tab shell. Each tab keeps its own state (IndexedStack).
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.guide, builder: (_, __) => const WasteGuideScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.nearby, builder: (_, __) => const NearbyScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.profile, builder: (_, __) => const ProfileScreen())]),
        ],
      ),

      GoRoute(
        path: '/waste-item/:id',
        builder: (_, s) => WasteItemDetailsScreen(itemId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/centre/:id',
        builder: (_, s) => CentreDetailsScreen(centreId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/campaign/:id',
        builder: (_, s) => CampaignDetailsScreen(campaignId: s.pathParameters['id']!),
      ),

      // Scanner flow (full-screen, outside the tab bar)
      GoRoute(path: Routes.scanner, builder: (_, __) => const ScannerScreen()),
      GoRoute(path: Routes.scanPreview, builder: (_, __) => const ScanPreviewScreen()),
      GoRoute(path: Routes.scanProcessing, builder: (_, __) => const ScanProcessingScreen()),
      GoRoute(path: Routes.scanResult, builder: (_, __) => const ScanResultScreen()),

      // Reports
      GoRoute(path: Routes.reportIntro, builder: (_, __) => const ReportIntroScreen()),
      GoRoute(
        path: Routes.reportForm,
        builder: (_, s) => ReportFormScreen(initialCategory: s.uri.queryParameters['category']),
      ),
      GoRoute(
        path: '/report/done/:id',
        builder: (_, s) => ReportConfirmationScreen(reportId: s.pathParameters['id']!),
      ),
      GoRoute(path: Routes.myReports, builder: (_, __) => const MyReportsScreen()),
      GoRoute(
        path: '/reports/:id',
        builder: (_, s) => ReportDetailsScreen(reportId: s.pathParameters['id']!),
      ),

      GoRoute(path: Routes.notifications, builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: Routes.reminders, builder: (_, __) => const RemindersScreen()),
      GoRoute(
        path: Routes.history,
        builder: (_, s) => HistoryScreen(initialFilter: s.uri.queryParameters['filter']),
      ),
      GoRoute(path: Routes.settings, builder: (_, __) => const SettingsScreen()),
      GoRoute(path: Routes.editProfile, builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: Routes.about, builder: (_, __) => const AboutScreen()),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('This page could not be found.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => context.go(Routes.home), child: const Text('Back to Home')),
            ],
          ),
        ),
      ),
    ),
  );
}
