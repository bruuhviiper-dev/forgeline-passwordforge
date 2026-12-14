import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/common/app_state.dart';
import '../data/models/password_job.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/protect/protect_screen.dart';
import '../screens/unlock/unlock_screen.dart';
import '../screens/result/result_screen.dart';
import '../screens/paywall/paywall_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../shared/main_shell.dart';

class AppRouter {
  static final _rootKey  = GlobalKey<NavigatorState>();
  static final _shellKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    redirect: (context, state) {
      final done = context.read<AppState>().onboardingDone;
      if (!done && !state.matchedLocation.startsWith('/onboarding')) {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (ctx, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/protect',
        parentNavigatorKey: _rootKey,
        builder: (ctx, _) => const ProtectScreen(),
      ),
      GoRoute(
        path: '/unlock',
        parentNavigatorKey: _rootKey,
        builder: (ctx, _) => const UnlockScreen(),
      ),
      GoRoute(
        path: '/result',
        parentNavigatorKey: _rootKey,
        builder: (ctx, state) =>
            ResultScreen(job: state.extra! as PasswordJob),
      ),
      GoRoute(
        path: '/paywall',
        parentNavigatorKey: _rootKey,
        builder: (ctx, _) => const PaywallScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (ctx, _, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/',         builder: (ctx, _) => const HomeScreen()),
          GoRoute(path: '/settings', builder: (ctx, _) => const SettingsScreen()),
        ],
      ),
    ],
  );
}
