import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../data/providers.dart';
import 'today_view.dart';

/// The day picked in the day strip; null means today.
final selectedDayProvider = NotifierProvider<SelectedDay, LocalDate?>(
  SelectedDay.new,
);

class SelectedDay extends Notifier<LocalDate?> {
  @override
  LocalDate? build() {
    // Back to today when the date changes.
    ref.watch(todayProvider);
    return null;
  }

  /// Selects [date]; selecting today stores null.
  void select(LocalDate? date) =>
      state = date == ref.read(todayProvider) ? null : date;
}

/// Today's plan, tasks and day-strip data, computed by the engine from the
/// active plan and the event log.
final todayViewProvider = Provider<AsyncValue<TodayView>>((ref) {
  final plan = ref.watch(activePlanProvider);
  final events = ref.watch(eventsProvider);
  if (plan.hasError) return AsyncError(plan.error!, plan.stackTrace!);
  if (events.hasError) return AsyncError(events.error!, events.stackTrace!);
  if (!plan.hasValue || !events.hasValue) return const AsyncLoading();
  return AsyncData(
    TodayView(
      today: ref.watch(todayProvider),
      plan: plan.value,
      events: events.value!,
      hijriOffset: ref.watch(settingsProvider.select((s) => s.hijriOffset)),
    ),
  );
});
