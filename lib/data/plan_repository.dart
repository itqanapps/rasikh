import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'database.dart';

/// A stored plan with its bookkeeping fields.
class StoredPlan {
  /// Creates the record.
  const StoredPlan({
    required this.plan,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  /// The plan.
  final Plan plan;

  /// Whether this is the active plan.
  final bool isActive;

  /// When the row was created.
  final DateTime createdAt;

  /// When the plan was last saved.
  final DateTime updatedAt;
}

/// Reads and writes plans. The MVP uses one active plan.
///
/// Saving replaces the stored plan; edits apply from today because history
/// lives in the event log, which is never rewritten.
class PlanRepository {
  /// Creates the repository on [db]; [clock] supplies timestamps.
  PlanRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// The active plan (null if none), updated on change.
  Stream<Plan?> watchActive() => _active().watchSingleOrNull().map(
    (row) => row == null ? null : _decode(row),
  );

  /// The active plan, or null if none.
  Future<Plan?> active() async {
    final row = await _active().getSingleOrNull();
    return row == null ? null : _decode(row);
  }

  /// All stored plans, oldest first.
  Future<List<StoredPlan>> all() async {
    final rows = await (_db.select(
      _db.plans,
    )..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).get();
    return [for (final row in rows) fromRow(row)];
  }

  /// Inserts or updates [plan]. A plan saved while no plan is active becomes
  /// the active one.
  Future<void> save(Plan plan) => _db.transaction(() async {
    final now = _clock().toUtc();
    final existing = await (_db.select(
      _db.plans,
    )..where((t) => t.id.equals(plan.id))).getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.plans)..where((t) => t.id.equals(plan.id))).write(
        PlansCompanion(
          name: Value(plan.name),
          config: Value(jsonEncode(plan.toJson())),
          updatedAt: Value(now),
        ),
      );
      return;
    }
    final hasActive = await _active().getSingleOrNull() != null;
    await _db
        .into(_db.plans)
        .insert(
          toRow(
            StoredPlan(
              plan: plan,
              isActive: !hasActive,
              createdAt: now,
              updatedAt: now,
            ),
          ),
        );
  });

  /// Makes the plan with [id] the only active plan.
  Future<void> setActive(String id) => _db.transaction(() async {
    final exists = await (_db.select(
      _db.plans,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (exists == null) throw StateError('No plan with id $id');
    await _db
        .update(_db.plans)
        .write(const PlansCompanion(isActive: Value(false)));
    await (_db.update(_db.plans)..where((t) => t.id.equals(id))).write(
      const PlansCompanion(isActive: Value(true)),
    );
  });

  /// Deletes the plan with [id], if any.
  Future<void> delete(String id) =>
      (_db.delete(_db.plans)..where((t) => t.id.equals(id))).go();

  /// Replaces all plans with [plans] in one transaction.
  Future<void> replaceAll(Iterable<StoredPlan> plans) =>
      _db.transaction(() async {
        await _db.delete(_db.plans).go();
        await _db.batch(
          (b) => b.insertAll(_db.plans, [for (final p in plans) toRow(p)]),
        );
      });

  SimpleSelectStatement<$PlansTable, PlanRow> _active() => _db.select(_db.plans)
    ..where((t) => t.isActive.equals(true))
    ..limit(1);

  static Plan _decode(PlanRow row) =>
      Plan.fromJson((jsonDecode(row.config) as Map).cast<String, Object?>());

  /// Maps a stored plan to its row.
  static PlansCompanion toRow(StoredPlan stored) => PlansCompanion.insert(
    id: stored.plan.id,
    name: stored.plan.name,
    isActive: Value(stored.isActive),
    config: jsonEncode(stored.plan.toJson()),
    createdAt: stored.createdAt.toUtc(),
    updatedAt: stored.updatedAt.toUtc(),
  );

  /// Maps a row back; throws a [FormatException] if the plan JSON is invalid.
  static StoredPlan fromRow(PlanRow row) => StoredPlan(
    plan: _decode(row),
    isActive: row.isActive,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
