import 'database.dart';
import 'settings.dart';

/// Reads and writes app settings.
class SettingsRepository {
  /// Creates the repository on [db].
  SettingsRepository(this._db);

  final AppDatabase _db;

  /// The current settings.
  Future<AppSettings> load() async =>
      AppSettings(_toMap(await _db.select(_db.settings).get()));

  /// The settings, updated on change.
  Stream<AppSettings> watch() =>
      _db.select(_db.settings).watch().map((rows) => AppSettings(_toMap(rows)));

  /// Stores [value] for [setting].
  Future<void> set<T>(Setting<T> setting, T value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          key: setting.key,
          value: setting.encode(value),
        ),
      );

  /// Stores [language] with its default digit style in one transaction, so
  /// watchers see both change together.
  Future<void> setLanguage(AppLanguage language) => _db.transaction(() async {
    await set(SettingKeys.language, language);
    await set(SettingKeys.digits, language.defaultDigits);
  });

  /// Removes the stored value of [setting], restoring its default.
  Future<void> reset(Setting<Object?> setting) =>
      (_db.delete(_db.settings)..where((t) => t.key.equals(setting.key))).go();

  /// Replaces all stored settings with raw [values] in one transaction.
  Future<void> replaceAll(Map<String, String> values) =>
      _db.transaction(() async {
        await _db.delete(_db.settings).go();
        await _db.batch(
          (b) => b.insertAll(_db.settings, [
            for (final MapEntry(:key, :value) in values.entries)
              SettingsCompanion.insert(key: key, value: value),
          ]),
        );
      });

  static Map<String, String> _toMap(List<SettingRow> rows) => {
    for (final row in rows) row.key: row.value,
  };
}
