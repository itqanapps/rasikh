import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/more/more_screen.dart';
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
}

/// The app router: one branch per bottom tab, each keeping its own stack.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.today,
    routes: [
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
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) {
  return StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (context, state) => screen)],
  );
}
