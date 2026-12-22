import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/lifecycle.dart';
import '../../app/router.dart';
import '../today/today_controller.dart';
import 'widget_bridge.dart';

/// Follows a tap on the home-screen widget: opens Today (on the tapped day)
/// or plan setup. Watched by the app root; checks on start and on every
/// resume.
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
      }
    }),
  );
});
