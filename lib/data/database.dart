import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// The event log: the source of truth for all derived state.
///
/// Common fields are columns (for ordering and queries); the remaining
/// type-specific fields of the event JSON are kept in [data].
@DataClassName('EventRow')
@TableIndex(name: 'events_by_date', columns: {#date, #createdAt})
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();

  /// First ayah (global index) of range events, null otherwise.
  IntColumn get start => integer().nullable()();

  /// Last ayah (global index) of range events, null otherwise.
  IntColumn get end => integer().nullable()();

  /// The day the event belongs to (ISO `yyyy-mm-dd`).
  TextColumn get date => text()();

  /// When the event was recorded (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Type-specific fields as a JSON object.
  TextColumn get data => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Plans, stored as `rasikh_core` plan JSON.
@DataClassName('PlanRow')
class Plans extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();

  /// The plan JSON (`Plan.toJson`).
  TextColumn get config => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key-value app settings; values are encoded as strings.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The app's SQLite database.
@DriftDatabase(tables: [Events, Plans, Settings])
class AppDatabase extends _$AppDatabase {
  /// Creates the database on [executor] (an in-memory one in tests).
  AppDatabase(super.executor);

  /// Opens the on-device database file.
  AppDatabase.open() : super(driftDatabase(name: 'rasikh'));

  @override
  int get schemaVersion => 1;

  // Schema changes: bump [schemaVersion], run
  // `dart run drift_dev make-migrations` and add the step in `onUpgrade`
  // (with the generated `stepByStep` helper).
  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}
