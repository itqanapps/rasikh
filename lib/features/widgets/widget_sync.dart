import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../../app/lifecycle.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../progress/progress_view.dart';
import '../today/today_controller.dart';
import 'widget_bridge.dart';
import 'widget_snapshot.dart';

/// Keeps the home-screen widget snapshot (Today and Progress widgets) in
/// step with the plan, the event log and the settings it shows. Watched by
/// the app root, so it also runs on start, on resume and when the date
/// changes (today moves on).
final widgetSyncProvider = Provider<void>((ref) {
  ref.watch(appResumeProvider);
  final view = ref.watch(todayViewProvider).value;
  final progress = ref.watch(progressViewProvider).value;
  final settings = ref.watch(settingsProvider);
  if (view == null || progress == null) return;
  final writer = ref.read(_writerProvider);
  final language = settings.language;
  unawaited(
    writer.write(() {
      final snapshot = buildWidgetSnapshot(
        view: view,
        settings: settings,
        l10n: lookupAppLocalizations(Locale(language.name)),
        progress: progress,
      );
      return jsonEncode(snapshot);
    }),
  );
});

final _writerProvider = Provider(
  (ref) => WidgetSnapshotWriter(ref.read(homeWidgetProvider)),
);

/// Writes snapshots to the widget, skipping one equal to the last written.
class WidgetSnapshotWriter {
  WidgetSnapshotWriter(this.bridge);

  final HomeWidgetBridge bridge;
  String? _last;
  Future<void>? _dateSymbols;

  /// Builds a snapshot with [build] and saves it if it changed.
  Future<void> write(String Function() build) async {
    // Weekday names come from intl's date symbols.
    await (_dateSymbols ??= initializeDateFormatting());
    final json = build();
    if (json == _last) return;
    _last = json;
    await bridge.save(json);
  }
}
