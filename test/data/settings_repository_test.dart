import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/shared/format/digits.dart';

import 'test_db.dart';

void main() {
  late SettingsRepository repo;

  setUp(() => repo = SettingsRepository(memoryDatabase()));

  test('defaults when nothing is stored', () async {
    final s = await repo.load();
    expect(s.values, isEmpty);
    expect(s.language, AppLanguage.ar);
    expect(s.digits, DigitStyle.arabicIndic);
    expect(s.themeMode, ThemeMode.system);
    expect(s.calendarDisplay, CalendarDisplay.hijri);
    expect(s.primaryCalendar, CalendarSystem.hijri);
    expect(s.hijriOffset, 0);
    expect(s.weekStart, DateTime.sunday);
    expect(s.notificationsEnabled, isTrue);
    expect(s.notificationTime, const TimeOfDay(hour: 20, minute: 0));
    expect(s.estimatedCompletion, isFalse);
    expect(s.mushafLayout, 'madani');
    expect(s.onboardingDone, isFalse);
  });

  test('stores and reads typed values', () async {
    await repo.set(SettingKeys.language, AppLanguage.en);
    await repo.set(SettingKeys.digits, DigitStyle.western);
    await repo.set(SettingKeys.themeMode, ThemeMode.dark);
    await repo.set(SettingKeys.calendarDisplay, CalendarDisplay.both);
    await repo.set(SettingKeys.primaryCalendar, CalendarSystem.gregorian);
    await repo.set(SettingKeys.hijriOffset, -1);
    await repo.set(SettingKeys.weekStart, DateTime.saturday);
    await repo.set(SettingKeys.notificationsEnabled, false);
    await repo.set(
      SettingKeys.notificationTime,
      const TimeOfDay(hour: 5, minute: 7),
    );
    await repo.set(SettingKeys.estimatedCompletion, true);
    await repo.set(SettingKeys.onboardingDone, true);

    final s = await repo.load();
    expect(s.language, AppLanguage.en);
    expect(s.digits, DigitStyle.western);
    expect(s.themeMode, ThemeMode.dark);
    expect(s.calendarDisplay, CalendarDisplay.both);
    expect(s.primaryCalendar, CalendarSystem.gregorian);
    expect(s.hijriOffset, -1);
    expect(s.weekStart, DateTime.saturday);
    expect(s.notificationsEnabled, isFalse);
    expect(s.notificationTime, const TimeOfDay(hour: 5, minute: 7));
    expect(s.estimatedCompletion, isTrue);
    expect(s.onboardingDone, isTrue);
    expect(s.values['notificationTime'], '05:07');
  });

  test('overwrites and resets a value', () async {
    await repo.set(SettingKeys.hijriOffset, 1);
    await repo.set(SettingKeys.hijriOffset, 2);
    expect((await repo.load()).hijriOffset, 2);
    await repo.reset(SettingKeys.hijriOffset);
    expect((await repo.load()).values, isEmpty);
  });

  test('invalid stored values fall back to defaults', () async {
    await repo.replaceAll({
      'language': 'fr',
      'hijriOffset': '5',
      'weekStart': 'x',
      'notificationsEnabled': 'yes',
      'notificationTime': '25:00',
      'unknownKey': 'kept',
    });
    final s = await repo.load();
    expect(s.language, AppLanguage.ar);
    expect(s.hijriOffset, 0);
    expect(s.weekStart, DateTime.sunday);
    expect(s.notificationsEnabled, isTrue);
    expect(s.notificationTime, const TimeOfDay(hour: 20, minute: 0));
    expect(s.values['unknownKey'], 'kept');
  });

  test('watch emits changes', () async {
    final stream = repo.watch().map((s) => s.digits);
    expect(stream, emitsInOrder([DigitStyle.arabicIndic, DigitStyle.western]));
    await Future<void>.delayed(Duration.zero);
    await repo.set(SettingKeys.digits, DigitStyle.western);
  });

  test('copyWith returns a new snapshot', () {
    const s = AppSettings();
    final t = s.copyWith(SettingKeys.weekStart, DateTime.monday);
    expect(s.weekStart, DateTime.sunday);
    expect(t.weekStart, DateTime.monday);
  });
}
