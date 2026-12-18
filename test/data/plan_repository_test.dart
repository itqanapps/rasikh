import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh_core/rasikh_core.dart';

import 'fixtures.dart';
import 'test_db.dart';

void main() {
  late PlanRepository repo;
  var now = DateTime.utc(2026, 12, 1, 8);

  setUp(() {
    now = DateTime.utc(2026, 12, 1, 8);
    repo = PlanRepository(memoryDatabase(), clock: () => now);
  });

  test('no active plan at first', () async {
    expect(await repo.active(), isNull);
    expect(await repo.all(), isEmpty);
  });

  test('first saved plan becomes active', () async {
    final plan = samplePlan();
    await repo.save(plan);
    expect(await repo.active(), plan);
    final stored = (await repo.all()).single;
    expect(stored.isActive, isTrue);
    expect(stored.createdAt, now);
    expect(stored.updatedAt, now);
  });

  test('saving again updates the plan and keeps it active', () async {
    await repo.save(samplePlan());
    now = now.add(const Duration(days: 3));
    final edited = samplePlan().copyWith(
      name: 'Edited',
      missedPolicy: MissedPolicy.skip,
    );
    await repo.save(edited);
    expect(await repo.active(), edited);
    final stored = (await repo.all()).single;
    expect(stored.plan.name, 'Edited');
    expect(stored.isActive, isTrue);
    expect(stored.createdAt, DateTime.utc(2026, 12, 1, 8));
    expect(stored.updatedAt, now);
  });

  test('a second plan is not activated until setActive', () async {
    final first = samplePlan();
    final second = samplePlan(id: 'p2', name: 'Monthly');
    await repo.save(first);
    await repo.save(second);
    expect(await repo.active(), first);

    await repo.setActive('p2');
    expect(await repo.active(), second);
    final active = [
      for (final p in await repo.all())
        if (p.isActive) p,
    ];
    expect(active.single.plan.id, 'p2');
  });

  test('setActive of an unknown id throws', () async {
    expect(repo.setActive('nope'), throwsStateError);
  });

  test('delete removes a plan', () async {
    await repo.save(samplePlan());
    await repo.delete('p1');
    expect(await repo.active(), isNull);
  });

  test('watchActive emits the active plan', () async {
    final plan = samplePlan();
    expect(repo.watchActive(), emitsInOrder([null, plan]));
    await Future<void>.delayed(Duration.zero);
    await repo.save(plan);
  });

  test('replaceAll stores plans with their flags', () async {
    await repo.save(samplePlan(id: 'old'));
    final plans = [
      StoredPlan(
        plan: samplePlan(),
        isActive: false,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 2, 1),
      ),
      StoredPlan(
        plan: samplePlan(id: 'p2'),
        isActive: true,
        createdAt: DateTime.utc(2026, 3, 1),
        updatedAt: DateTime.utc(2026, 3, 2),
      ),
    ];
    await repo.replaceAll(plans);
    final stored = await repo.all();
    expect([for (final p in stored) p.plan.id], ['p1', 'p2']);
    expect((await repo.active())!.id, 'p2');
    expect(stored.first.updatedAt, DateTime.utc(2026, 2, 1));
  });
}
