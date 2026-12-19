import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../services/diagnostics/log_error.dart';
import '../../services/notifications.dart';
import 'onboarding_draft.dart';

final onboardingProvider =
    NotifierProvider.autoDispose<OnboardingController, OnboardingDraft>(
      OnboardingController.new,
    );

/// Holds the first-run answers and saves them at the end.
class OnboardingController extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() {
    final settings = ref.read(settingsProvider);
    return OnboardingDraft(
      notificationsEnabled: settings.notificationsEnabled,
      notificationTime: settings.notificationTime,
    );
  }

  void toggleJuz(int juz) =>
      state = state.copyWith(juz: _toggle(state.juz, juz));

  void toggleSurah(int surah) =>
      state = state.copyWith(surahs: _toggle(state.surahs, surah));

  void addRange(AyahRange range) =>
      state = state.copyWith(custom: [...state.custom, range]);

  void removeRange(AyahRange range) => state = state.copyWith(
    custom: [
      for (final r in state.custom)
        if (r != range) r,
    ],
  );

  void setStrength(Strength strength) =>
      state = state.copyWith(strength: strength);

  /// Clears everything marked as memorized.
  void clearImport() =>
      state = state.copyWith(juz: const {}, surahs: const {}, custom: const []);

  void setMemorizeNew(bool value) => state = state.copyWith(memorizeNew: value);

  void setUnit(AmountUnit unit) => state = state.copyWith(
    unit: unit,
    amount: unit == AmountUnit.ayahs ? 5 : 1,
  );

  void setAmount(int amount) => state = state.copyWith(amount: amount);

  void setStart(int ayah) => state = state.copyWith(startAt: ayah);

  void setPreset(PlanPreset preset) => state = state.copyWith(preset: preset);

  void toggleRestDay(int weekday) => state = state.copyWith(
    restWeekdays: _toggle(state.restWeekdays, weekday),
  );

  void setNotifications(bool enabled) =>
      state = state.copyWith(notificationsEnabled: enabled);

  void setNotificationTime(TimeOfDay time) =>
      state = state.copyWith(notificationTime: time);

  /// Resets the answers of a skipped step to their defaults.
  void resetStep(OnboardingStep step) {
    const d = OnboardingDraft();
    final s = state;
    state = switch (step) {
      OnboardingStep.welcome => s,
      OnboardingStep.memorized => OnboardingDraft(
        memorizeNew: s.memorizeNew,
        unit: s.unit,
        amount: s.amount,
        startAt: s.startAt,
        preset: s.preset,
        restWeekdays: s.restWeekdays,
        notificationsEnabled: s.notificationsEnabled,
        notificationTime: s.notificationTime,
      ),
      OnboardingStep.newMemorization => OnboardingDraft(
        juz: s.juz,
        surahs: s.surahs,
        custom: s.custom,
        strength: s.strength,
        preset: s.preset,
        restWeekdays: s.restWeekdays,
        notificationsEnabled: s.notificationsEnabled,
        notificationTime: s.notificationTime,
      ),
      OnboardingStep.preset => s.copyWith(preset: d.preset),
      OnboardingStep.restDays => s.copyWith(restWeekdays: const {}),
      OnboardingStep.notification => s.copyWith(
        notificationsEnabled: d.notificationsEnabled,
        notificationTime: d.notificationTime,
      ),
    };
  }

  /// Longest wait for the system's answer to the notification prompt.
  static const permissionTimeout = Duration(seconds: 45);

  /// Set once the plan and the imported material are stored, so finishing
  /// again after a failure does not store them twice.
  bool _saved = false;

  /// Saves the plan, the imported material and the notification setting,
  /// and marks setup as done. A reminder that is on asks the system for
  /// permission first; only a clear "no" turns it off. When the system does
  /// not answer in time the reminder stays on and Settings shows whether
  /// notifications are allowed.
  Future<void> finish({required String planName}) async {
    final draft = state;
    if (!_saved) {
      final today = ref.read(todayProvider);
      final plan = draft.buildPlan(id: newId(), name: planName, today: today);
      await ref.read(planRepositoryProvider).save(plan);
      final events = draft.importEvents(today, newId: newId);
      if (events.isNotEmpty) {
        await ref.read(eventsRepositoryProvider).addAll(events);
      }
      _saved = true;
    }
    var remind = draft.notificationsEnabled;
    if (remind) {
      final answer = await guarded<bool?>(
        'setup.permission',
        ref.read(reminderServiceProvider).requestPermission(),
        timeout: permissionTimeout,
        fallback: null,
      );
      remind = answer != false;
    }
    final settings = ref.read(settingsProvider.notifier);
    await settings.set(SettingKeys.notificationsEnabled, remind);
    await settings.set(SettingKeys.notificationTime, draft.notificationTime);
    await settings.set(SettingKeys.onboardingDone, true);
  }

  /// Skips setup entirely: no plan is created.
  Future<void> skipAll() =>
      ref.read(settingsProvider.notifier).set(SettingKeys.onboardingDone, true);

  static Set<int> _toggle(Set<int> set, int value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};
}

/// The steps of first-run setup, in order.
enum OnboardingStep {
  welcome,
  memorized,
  newMemorization,
  preset,
  restDays,
  notification,
}
