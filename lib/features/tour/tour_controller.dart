import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../data/settings.dart';

/// What a tour step points at.
enum TourTarget { task, dayStrip, progressTab, planTab, moreTab }

/// Widgets the tour highlights register under these keys.
class TourKeys {
  final task = GlobalKey(debugLabel: 'tour.task');
  final dayStrip = GlobalKey(debugLabel: 'tour.dayStrip');
  final navBar = GlobalKey(debugLabel: 'tour.navBar');
}

final tourKeysProvider = Provider<TourKeys>((ref) => TourKeys());

/// The steps of the tour, in order.
const tourSteps = TourTarget.values;

/// The current tour step, or null when the tour is not showing.
final tourProvider = NotifierProvider<TourController, int?>(TourController.new);

class TourController extends Notifier<int?> {
  @override
  int? build() => null;

  /// Starts (or restarts) the tour at its first step.
  void start() => state = 0;

  /// Moves to the next step, or ends the tour after the last one.
  Future<void> next() async {
    final step = state;
    if (step == null) return;
    if (step + 1 < tourSteps.length) {
      state = step + 1;
    } else {
      await end();
    }
  }

  /// Ends the tour (finished or skipped); it is not shown again by itself.
  Future<void> end() async {
    state = null;
    await ref.read(settingsProvider.notifier).set(SettingKeys.tourSeen, true);
  }
}
