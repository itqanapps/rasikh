import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/preferences.dart';
import 'package:rasikh/data/providers.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/shared/format/digits.dart';

import '../data/test_db.dart';

void main() {
  test('defaults: Arabic, system theme, Arabic-Indic digits', () {
    final container = testContainer();
    expect(container.read(localeProvider), const Locale('ar'));
    expect(container.read(themeModeProvider), ThemeMode.system);
    expect(container.read(digitStyleProvider), DigitStyle.arabicIndic);
  });

  test('changes are stored and reflected', () async {
    final db = memoryDatabase();
    final container = testContainer(db: db);
    final sub = container.listen(settingsProvider, (_, _) {});
    addTearDown(sub.close);
    final settings = container.read(settingsProvider.notifier);

    await settings.set(SettingKeys.language, AppLanguage.en);
    await settings.set(SettingKeys.themeMode, ThemeMode.dark);
    await settings.set(SettingKeys.digits, DigitStyle.western);
    await pumpEventQueue();

    expect(container.read(localeProvider), const Locale('en'));
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(container.read(digitStyleProvider), DigitStyle.western);

    final stored = await SettingsRepository(db).load();
    expect(stored.language, AppLanguage.en);
    expect(stored.themeMode, ThemeMode.dark);
    expect(stored.digits, DigitStyle.western);
  });

  test('starts from the settings loaded at startup', () async {
    final db = memoryDatabase();
    final repo = SettingsRepository(db);
    await repo.set(SettingKeys.language, AppLanguage.en);
    final container = testContainer(db: db, initial: await repo.load());
    expect(container.read(localeProvider), const Locale('en'));
  });

  test('follows changes made through the repository', () async {
    final db = memoryDatabase();
    final container = testContainer(db: db);
    final sub = container.listen(themeModeProvider, (_, _) {});
    addTearDown(sub.close);

    await SettingsRepository(db).set(SettingKeys.themeMode, ThemeMode.light);
    await pumpEventQueue();
    expect(container.read(themeModeProvider), ThemeMode.light);
  });
}
