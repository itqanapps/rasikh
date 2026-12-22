import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../services/diagnostics/log_error.dart';

/// Where a tap on the home-screen widget asks the app to go.
sealed class WidgetLaunch {
  const WidgetLaunch();

  /// Parses what the native side reports; null for nothing or unknown.
  static WidgetLaunch? fromMap(Map<Object?, Object?>? map) {
    switch (map?['route']) {
      case 'setup':
        return const SetupLaunch();
      case 'today':
        final date = map?['date'];
        return TodayLaunch(date is String ? _parseDate(date) : null);
    }
    return null;
  }
}

LocalDate? _parseDate(String iso) {
  try {
    return LocalDate.parse(iso);
  } on FormatException {
    return null;
  }
}

/// Open Today, on [date] when given.
final class TodayLaunch extends WidgetLaunch {
  const TodayLaunch([this.date]);

  final LocalDate? date;

  @override
  bool operator ==(Object other) => other is TodayLaunch && other.date == date;

  @override
  int get hashCode => date.hashCode;
}

/// Open plan setup.
final class SetupLaunch extends WidgetLaunch {
  const SetupLaunch();

  @override
  bool operator ==(Object other) => other is SetupLaunch;

  @override
  int get hashCode => 0;
}

/// The app's side of the home-screen widget.
abstract interface class HomeWidgetBridge {
  /// Stores the widget [snapshot] (JSON) and redraws the placed widgets.
  Future<void> save(String snapshot);

  /// The tap that opened or resumed the app from the widget, once; null
  /// when the app was not opened from the widget.
  Future<WidgetLaunch?> takeLaunch();

  /// Whether the system offers wallpaper colors to widgets (Android 12+).
  Future<bool> supportsDynamicColors();
}

/// No widget on this platform.
final class NoHomeWidget implements HomeWidgetBridge {
  const NoHomeWidget();

  @override
  Future<void> save(String snapshot) async {}

  @override
  Future<WidgetLaunch?> takeLaunch() async => null;

  @override
  Future<bool> supportsDynamicColors() async => false;
}

/// The Android widget, over the `rasikh/widget` channel.
final class ChannelHomeWidget implements HomeWidgetBridge {
  const ChannelHomeWidget();

  static const _channel = MethodChannel('rasikh/widget');

  @override
  Future<void> save(String snapshot) async {
    try {
      await _channel.invokeMethod<void>('save', snapshot);
    } on Object catch (e, s) {
      logError('widget.save', e, s);
    }
  }

  @override
  Future<WidgetLaunch?> takeLaunch() async {
    try {
      final map = await _channel.invokeMethod<Map<Object?, Object?>>(
        'takeLaunch',
      );
      return WidgetLaunch.fromMap(map);
    } on Object catch (e, s) {
      logError('widget.launch', e, s);
      return null;
    }
  }

  @override
  Future<bool> supportsDynamicColors() async {
    try {
      return await _channel.invokeMethod<bool>('supportsDynamicColors') ??
          false;
    } on Object {
      return false;
    }
  }
}

/// The widget bridge. Overridden in `main` on Android.
final homeWidgetProvider = Provider<HomeWidgetBridge>(
  (ref) => const NoHomeWidget(),
);

/// Whether the wallpaper-colors switch applies on this device.
final widgetDynamicColorsSupportedProvider = FutureProvider<bool>(
  (ref) => ref.watch(homeWidgetProvider).supportsDynamicColors(),
);
