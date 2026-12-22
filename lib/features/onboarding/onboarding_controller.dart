import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../data/ids.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../services/diagnostics/log_error.dart';
import '../../services/notifications.dart';
import 'import_portion.dart';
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

  void toggleJuz(int juz) => _toggle(ImportPortion.juz(juz));

  void toggleSurah(int surah) => _toggle(ImportPortion.surah(surah));

  /// Selects all of [surahs], or clears them if all are selected already.
  void toggleSurahs(Iterable<int> surahs) {
    final picked = [for (final s in surahs) ImportPortion.surah(s)];
    final all = picked.every(state.portions.containsKey);
    state = state.copyWith(
      portions: {
        for (final MapEntry(:key, :value) in state.portions.entries)
          if (!(all && picked.contains(key))) key: value,
        if (!all)
          for (final p in picked)
            if (!state.portions.containsKey(p)) p: Strength.solid,
      },
    );
  }

  void addRange(AyahRange range) => state = state.copyWith(
    portions: {...state.portions, ImportPortion.range(range): Strength.solid},
  );

  void removeRange(AyahRange range) => state = state.copyWith(
    portions: {...state.portions}..remove(ImportPortion.range(range)),
  );

  /// Sets how well [portion] is known.
  void setStrength(ImportPortion portion, Strength strength) =>
      state = state.copyWith(portions: {...state.portions, portion: strength});

  /// Sets how well every portion is known.
  void setAllStrengths(Strength strength) => state = state.copyWith(
    portions: {for (final p in state.portions.keys) p: strength},
  );

  /// Marks the whole Quran as memorized (every juz, keeping the strength
  /// of juz picked before), or clears the selection if it covers the whole
  /// Quran already.
  void toggleWholeQuran() {
    if (state.wholeQuran) return clearImport();
    state = state.copyWith(
      portions: {
        for (var j = 1; j <= 30; j++)
          ImportPortion.juz(j):
              state.portions[ImportPortion.juz(j)] ?? Strength.solid,
      },
    );
  }

  /// Clears everything marked as memorized.
  void clearImport() => state = state.copyWith(portions: const {});

  void _toggle(ImportPortion portion) => state = state.copyWith(
    portions: state.portions.containsKey(portion)
        ? ({...state.portions}..remove(portion))
        : {...state.portions, portion: Strength.solid},
  );

  void setMemorizeNew(bool value) => state = state.copyWith(memorizeNew: value);

  void setUnit(AmountUnit unit) => state = state.copyWith(
    unit: unit,
    amount: unit == AmountUnit.ayahs ? 5 : 1,
  );

  void setAmount(int amount) => state = state.copyWith(amount: amount);

  void setStart(int ayah) => state = state.copyWith(startAt: ayah);

  void setPreset(PlanPreset preset) => state = state.copyWith(preset: preset);

  /// Takes the recommended plan.
  void useRecommended() => state = state.copyWith(personalize: false);

  /// Chooses a preset instead of the recommended plan, starting from the
  /// recommended one's preset (or the preset chosen before).
  void personalize() => state = state.copyWith(
    personalize: true,
    preset: state.personalize
        ? state.chosenPreset
        : state.recommendation.preset,
  );

  void toggleRestDay(int weekday) => state = state.copyWith(
    restWeekdays: state.restWeekdays.contains(weekday)
        ? ({...state.restWeekdays}..remove(weekday))
        : {...state.restWeekdays, weekday},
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
        personalize: s.personalize,
        restWeekdays: s.restWeekdays,
        notificationsEnabled: s.notificationsEnabled,
        notificationTime: s.notificationTime,
      ),
      OnboardingStep.strength => s.copyWith(
        portions: {for (final p in s.portions.keys) p: Strength.solid},
      ),
      OnboardingStep.newMemorization => OnboardingDraft(
        portions: s.portions,
        preset: s.preset,
        personalize: s.personalize,
        restWeekdays: s.restWeekdays,
        notificationsEnabled: s.notificationsEnabled,
        notificationTime: s.notificationTime,
      ),
      OnboardingStep.recommended => s.copyWith(personalize: false),
      OnboardingStep.preset => s.copyWith(preset: s.recommendation.preset),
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
}

/// The steps of first-run setup, in order.
enum OnboardingStep {
  welcome,
  memorized,

  /// How well each memorized portion is known; only when something was
  /// marked as memorized.
  strength,

  /// Whether and how much to memorize; not when the whole Quran is
  /// memorized.
  newMemorization,

  /// The recommended plan, with "Personalize" leading to [preset].
  recommended,

  /// Preset cards; only after "Personalize".
  preset,
  restDays,
  notification,
}
