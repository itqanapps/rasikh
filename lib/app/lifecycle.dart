import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'clock.dart';

/// Counts how often the app came back to the foreground. Watch it to redo
/// work on resume (e.g. rescheduling reminders). Also moves "today" on when
/// the date changed while the app was in the background.
final appResumeProvider = NotifierProvider<AppResume, int>(AppResume.new);

class AppResume extends Notifier<int> {
  @override
  int build() {
    final listener = AppLifecycleListener(onResume: _resumed);
    ref.onDispose(listener.dispose);
    return 0;
  }

  void _resumed() {
    final now = LocalDate.fromDateTime(ref.read(clockProvider)());
    if (now != ref.read(todayProvider)) ref.invalidate(todayProvider);
    state++;
  }
}
