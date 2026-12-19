import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/tour/tour_controller.dart';
import '../features/tour/tour_overlay.dart';
import '../features/updates/update_checker.dart';
import '../l10n/app_localizations.dart';

/// Scaffold around the four main tabs with the bottom navigation bar. Also
/// runs the quiet update check (only in builds with an update source) and
/// shows the app tour.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return UpdateChecker(
      child: TourOverlay(
        child: Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            key: ref.watch(tourKeysProvider).navBar,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              // Tapping the current tab returns to its root.
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.calendar_today_outlined),
                selectedIcon: const Icon(Icons.calendar_today),
                label: l10n.tabToday,
              ),
              NavigationDestination(
                icon: const Icon(Icons.grid_view_outlined),
                selectedIcon: const Icon(Icons.grid_view_rounded),
                label: l10n.tabProgress,
              ),
              NavigationDestination(
                icon: const Icon(Icons.tune),
                label: l10n.tabPlan,
              ),
              NavigationDestination(
                icon: const Icon(Icons.more_horiz),
                label: l10n.tabMore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
