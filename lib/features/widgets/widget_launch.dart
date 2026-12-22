import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;

import '../../app/lifecycle.dart';
import '../../app/router.dart';
import '../../data/providers.dart';
import '../progress/mark_memorized_screen.dart';
import '../today/today_controller.dart';
import 'widget_bridge.dart';

/// Follows a tap on a home-screen widget: opens Today (on the tapped day),
/// plan setup, the Progress tab or the mark-memorized page. Watched by the
/// app root; checks on start and on every resume.
final widgetLaunchProvider = Provider<void>((ref) {
  ref.watch(appResumeProvider);
  unawaited(
    ref.read(homeWidgetProvider).takeLaunch().then((launch) {
      if (launch == null || !ref.mounted) return;
      final router = ref.read(routerProvider);
      switch (launch) {
        case SetupLaunch():
          router.push(AppRoutes.onboarding);
        case TodayLaunch(:final date):
          router.go(AppRoutes.today);
          ref.read(selectedDayProvider.notifier).select(date);
        case ProgressLaunch():
          router.go(AppRoutes.progress);
        case MarkMemorizedLaunch():
          router.go(AppRoutes.progress);
          // Over the tabs, like from the map; setup comes first if not done.
          if (!ref.read(settingsProvider).onboardingDone) return;
          unawaited(
            router.routerDelegate.navigatorKey.currentState?.push(
              MaterialPageRoute<void>(
                builder: (_) => const MarkMemorizedScreen(),
              ),
            ),
          );
      }
    }),
  );
});
