import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../helpers/app.dart';

AyahRange span(int s1, int a1, int s2, int a2) =>
    AyahRange(AyahRef(s1, a1).index, AyahRef(s2, a2).index);

/// A starter plan from 10 December with juz 30 imported and al-Fatiha
/// memorized on the two days before today, so today has new, near and far
/// tasks: «البقرة ١–٥», «الفاتحة» and the start of juz 30.
Future<Plan> seedStarter(
  AppDatabase db, {
  List<RestDay> restDays = const [],
}) async {
  final created = LocalDate(2026, 12, 10);
  final plan = PlanPreset.starter
      .build(id: 'p', name: 'للمبتدئ', createdAt: created)
      .copyWith(restDays: restDays);
  await PlanRepository(db).save(plan);
  final t = DateTime.utc(2026, 12, 10);
  await EventsRepository(db).addAll([
    Imported(
      id: 'i1',
      date: created,
      createdAt: t,
      range: madaniLayout.unitRange(QuranDivision.juz, 30),
      strength: Strength.solid,
    ),
    Memorized(
      id: 'm1',
      date: testToday.addDays(-2),
      createdAt: t.add(const Duration(days: 7)),
      range: span(1, 1, 1, 5),
    ),
    Memorized(
      id: 'm2',
      date: testToday.addDays(-1),
      createdAt: t.add(const Duration(days: 8)),
      range: span(1, 6, 1, 7),
    ),
  ]);
  await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
  return plan;
}
