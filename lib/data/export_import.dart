import 'dart:convert';

import 'package:rasikh_core/rasikh_core.dart';

import 'database.dart';
import 'events_repository.dart';
import 'plan_repository.dart';
import 'settings.dart';
import 'settings_repository.dart';

/// Value of the `format` field of export files.
const backupFormat = 'rasikh';

/// Current version of the export file format.
const backupVersion = 1;

/// Why an import file was rejected.
enum ImportErrorKind {
  /// The file is not valid JSON.
  notJson,

  /// The JSON is not a Rasikh export.
  notRasikh,

  /// The file was written by a newer (or unknown) format version.
  unsupportedVersion,

  /// The file is a Rasikh export but its content is invalid.
  invalidData,
}

/// A rejected import file.
class ImportException implements Exception {
  /// Creates the error.
  const ImportException(this.kind, [this.detail]);

  /// The kind of problem, for user-facing messages.
  final ImportErrorKind kind;

  /// Technical detail (not localized).
  final String? detail;

  @override
  String toString() =>
      'ImportException(${kind.name}${detail == null ? '' : ': $detail'})';
}

/// All user data: the content of an export file.
class Backup {
  /// Creates a backup.
  const Backup({
    required this.exportedAt,
    required this.appVersion,
    required this.settings,
    required this.plans,
    required this.events,
  });

  /// Parses and validates an export file's JSON.
  ///
  /// Throws an [ImportException] if it is not a valid Rasikh export.
  factory Backup.fromJson(Object? json) {
    if (json is! Map || json['format'] != backupFormat) {
      throw const ImportException(ImportErrorKind.notRasikh);
    }
    final version = json['version'];
    if (version is! int) {
      throw const ImportException(ImportErrorKind.invalidData, 'version');
    }
    if (version != backupVersion) {
      throw ImportException(ImportErrorKind.unsupportedVersion, '$version');
    }
    return _invalidOnError('document', () {
      final doc = json.cast<String, Object?>();
      final backup = Backup(
        exportedAt: _dateTime(doc['exportedAt']),
        appVersion: doc['appVersion'] as String,
        settings: (doc['settings'] as Map).map(
          (key, value) => MapEntry(key as String, value as String),
        ),
        plans: [
          for (final (i, item) in (doc['plans'] as List).indexed)
            _invalidOnError('plans[$i]', () => _plan(item)),
        ],
        events: [
          for (final (i, item) in (doc['events'] as List).indexed)
            _invalidOnError('events[$i]', () => Event.fromJson(_object(item))),
        ],
      );
      backup._checkConsistency();
      return backup;
    });
  }

  /// When the export was made.
  final DateTime exportedAt;

  /// Version of the app that made the export.
  final String appVersion;

  /// Raw stored settings by key.
  final Map<String, String> settings;

  /// All plans.
  final List<StoredPlan> plans;

  /// The whole event log.
  final List<Event> events;

  /// JSON representation (the export file content).
  Map<String, Object?> toJson() => {
    'format': backupFormat,
    'version': backupVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'appVersion': appVersion,
    'settings': settings,
    'plans': [
      for (final p in plans)
        {
          'isActive': p.isActive,
          'createdAt': p.createdAt.toUtc().toIso8601String(),
          'updatedAt': p.updatedAt.toUtc().toIso8601String(),
          'plan': p.plan.toJson(),
        },
    ],
    'events': [for (final e in events) e.toJson()],
  };

  void _checkConsistency() {
    void unique(Iterable<String> ids, String what) {
      final seen = <String>{};
      for (final id in ids) {
        if (!seen.add(id)) {
          throw ImportException(
            ImportErrorKind.invalidData,
            'duplicate $what id $id',
          );
        }
      }
    }

    unique(events.map((e) => e.id), 'event');
    unique(plans.map((p) => p.plan.id), 'plan');
    if (plans.where((p) => p.isActive).length > 1) {
      throw const ImportException(
        ImportErrorKind.invalidData,
        'more than one active plan',
      );
    }
  }

  static StoredPlan _plan(Object? item) {
    final json = _object(item);
    return StoredPlan(
      plan: Plan.fromJson(_object(json['plan'])),
      isActive: json['isActive'] as bool,
      createdAt: _dateTime(json['createdAt']),
      updatedAt: _dateTime(json['updatedAt']),
    );
  }

  static Map<String, Object?> _object(Object? value) =>
      (value as Map).cast<String, Object?>();

  static DateTime _dateTime(Object? value) => DateTime.parse(value as String);

  /// Runs [parse], turning any error into an [ImportException] that names
  /// [where] the problem is.
  static T _invalidOnError<T>(String where, T Function() parse) {
    try {
      return parse();
    } on ImportException {
      rethrow;
    } on Object catch (e) {
      throw ImportException(ImportErrorKind.invalidData, '$where: $e');
    }
  }
}

/// Reads all user data from [db].
Future<Backup> exportBackup(
  AppDatabase db, {
  required String appVersion,
  DateTime? now,
}) => db.transaction(
  () async => Backup(
    exportedAt: (now ?? DateTime.now()).toUtc(),
    appVersion: appVersion,
    settings: {
      for (final MapEntry(:key, :value) in (await SettingsRepository(
        db,
      ).load()).values.entries)
        if (!_deviceOnlyKeys.contains(key)) key: value,
    },
    plans: await PlanRepository(db).all(),
    events: await EventsRepository(db).all(),
  ),
);

/// Encodes [backup] as the export file text.
String encodeBackup(Backup backup) =>
    const JsonEncoder.withIndent('  ').convert(backup.toJson());

/// Parses export file [text]; throws an [ImportException] if it is invalid.
Backup decodeBackup(String text) {
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    throw ImportException(ImportErrorKind.notJson, e.message);
  }
  return Backup.fromJson(json);
}

/// Replaces all data in [db] with [backup], in one transaction.
Future<void> importBackup(AppDatabase db, Backup backup) =>
    db.transaction(() async {
      await EventsRepository(db).replaceAll(backup.events);
      await PlanRepository(db).replaceAll(backup.plans);
      final settings = SettingsRepository(db);
      final current = (await settings.load()).values;
      await settings.replaceAll({
        for (final MapEntry(:key, :value) in backup.settings.entries)
          if (!_deviceOnlyKeys.contains(key)) key: value,
        for (final key in _deviceOnlyKeys) key: ?current[key],
      });
    });

final _deviceOnlyKeys = {for (final s in SettingKeys.deviceOnly) s.key};
