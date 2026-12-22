import 'package:rasikh_core/rasikh_core.dart';

import '../../l10n/app_localizations.dart';
import 'digits.dart';

/// Labels for tracks, events and rules.
extension PlanText on AppLocalizations {
  /// Short track label, e.g. «مراجعة قريبة».
  String trackLabel(Track track) => switch (track) {
    Track.newMemorization => trackNew,
    Track.near => trackNear,
    Track.far => trackFar,
  };

  /// Track name for use inside a sentence, e.g. «المراجعة القريبة».
  String trackName(Track track) => switch (track) {
    Track.newMemorization => trackNameNew,
    Track.near => trackNameNear,
    Track.far => trackNameFar,
  };

  /// Label of a recorded event; [isNearRule] tells whether a revision's
  /// rule id belongs to near revision.
  String eventLabel(Event e, {required bool Function(String?) isNearRule}) =>
      switch (e) {
        Memorized() => trackNew,
        Revised(source: RevisionSource.map) => eventRevisedFree,
        Revised(:final ruleId) => isNearRule(ruleId) ? trackNear : trackFar,
        Imported(strength: Strength.weak) => eventImportedWeak,
        Imported() => eventImported,
        Unmarked() => eventUnmarked,
        Skipped(:final track) => eventSkipped(trackName(track)),
      };

  /// What a near selector covers, e.g. «آخر ٣ أيام حفظ»; null for rotation
  /// selectors.
  String? nearSelector(Selector selector, DigitStyle digits) {
    String f(int v) => formatInt(v, digits);
    return switch (selector) {
      MemDaysSelector(:final n) => selectorMemDays(n, f(n)),
      CalDaysSelector(:final n) => selectorCalDays(n, f(n)),
      LastPagesSelector(:final n) => selectorLastPages(n, f(n)),
      _ => null,
    };
  }

  /// Very short track label for previews, e.g. «قريبة».
  String trackShort(Track track) => switch (track) {
    Track.newMemorization => trackShortNew,
    Track.near => trackShortNear,
    Track.far => trackShortFar,
  };

  /// The name of a preset.
  String presetName(PlanPreset preset) => switch (preset) {
    PlanPreset.starter => presetStarter,
    PlanPreset.sabaqSabqiManzil => presetSsm,
    PlanPreset.weeklyKhatm => presetWeekly,
    PlanPreset.monthlyKhatm => presetMonthly,
    PlanPreset.custom => presetCustom,
  };

  /// A plain-language description of a preset's revision rules.
  String presetDescription(PlanPreset preset, DigitStyle digits) {
    String f(int v) => formatInt(v, digits);
    return switch (preset) {
      PlanPreset.starter => presetStarterDesc(f(3), f(7), f(30)),
      PlanPreset.sabaqSabqiManzil => presetSsmDesc(f(20), f(20)),
      PlanPreset.weeklyKhatm => presetWeeklyDesc(f(7)),
      PlanPreset.monthlyKhatm => presetMonthlyDesc(f(30)),
      PlanPreset.custom => presetCustomDesc,
    };
  }
}
