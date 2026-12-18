import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/more/more_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/today/today_screen.dart';
import 'home_shell.dart';

/// Top-level route paths.
abstract final class AppRoutes {
  static const today = '/today';
  static const progress = '/progress';
  static const plan = '/plan';
  static const more = '/more';
  static const onboarding = '/onboarding';
}

/// The app router: one branch per bottom tab, each keeping its own stack,
/// plus first-run setup, which is shown until it is done or skipped.
final routerProvider = Provider<GoRouter>((ref) {
  final onboardingDone = ValueNotifier(
    ref.read(settingsProvider).onboardingDone,
  );
  ref.listen(
    settingsProvider.select((s) => s.onboardingDone),
    (_, done) => onboardingDone.value = done,
  );
  final router = GoRouter(
    initialLocation: AppRoutes.today,
    refreshListenable: onboardingDone,
    redirect: (context, state) =>
        !onboardingDone.value && state.matchedLocation != AppRoutes.onboarding
        ? AppRoutes.onboarding
        : null,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(navigationShell: shell),
        branches: [
          _branch(AppRoutes.today, const TodayScreen()),
          _branch(AppRoutes.progress, const ProgressScreen()),
          _branch(AppRoutes.plan, const PlanScreen()),
          _branch(AppRoutes.more, const MoreScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    onboardingDone.dispose();
  });
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
