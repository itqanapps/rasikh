import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/services/diagnostics/text_store.dart';
import 'package:rasikh/services/reminder_schedule.dart';
import 'package:rasikh/services/reminder_watch.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../helpers/fake_reminders.dart';

void main() {
  final now = DateTime(2026, 12, 19, 9);
  late MemoryTextStore store;
  late FakeReminders fake;
  late List<int> wiped;

  ReminderSchedule schedule(List<DateTime> times) => ReminderSchedule(
    reminders: [
      for (final at in times)
        Reminder(
          id: reminderId(LocalDate.fromDateTime(at)),
          date: LocalDate.fromDateTime(at),
          at: at,
          title: 't',
          body: 'b',
        ),
    ],
    today: LocalDate.fromDateTime(now),
    todayClear: false,
    channelName: 'c',
    channelDescription: 'd',
  );

  final daily = schedule([
    for (var i = 0; i < 3; i++) DateTime(2026, 12, 19 + i, 20),
  ]);

  Future<bool> sync({
    String release = '1',
    String settings = 'on 20:00',
    DateTime? at,
    ReminderSchedule? next,
  }) => syncReminders(
    service: fake,
    watch: ReminderWatch(store, release: release),
    schedule: next ?? daily,
    settings: settings,
    now: at ?? now,
    onWiped: (n) async => wiped.add(n),
  );

  setUp(() {
    store = MemoryTextStore();
    fake = FakeReminders();
    wiped = [];
  });

  test(
    'nothing is expected on the first run; kept reminders are fine',
    () async {
      expect(await sync(), isTrue);
      expect(await sync(), isTrue);
      expect(wiped, isEmpty);
      expect(fake.applied, hasLength(2));
    },
  );

  test('notices wiped reminders, then schedules them again', () async {
    await sync();
    fake.armedAnswer = (_) => {};
    await sync();
    expect(wiped, [3]);
    expect(fake.applied, hasLength(2));
  });

  test('some reminders still set is not a wipe', () async {
    await sync();
    fake.armedAnswer = (ids) => {ids.last};
    await sync();
    expect(wiped, isEmpty);
  });

  test('not after an update, a settings change, or when unknown', () async {
    await sync();
    fake.armedAnswer = (_) => {};
    await sync(release: '2');
    await sync(release: '2', settings: 'on 21:00');
    expect(wiped, isEmpty);

    fake.armedAnswer = (_) => null;
    await sync(release: '2', settings: 'on 21:00');
    expect(wiped, isEmpty);
  });

  test('reminders due now or past are not expected', () async {
    await sync(next: schedule([DateTime(2026, 12, 19, 20)]));
    fake.armedAnswer = (_) => {};
    await sync(at: DateTime(2026, 12, 19, 19, 59));
    expect(wiped, isEmpty);
  });

  test('a failed schedule is not trusted next time', () async {
    fake.applyWorks = false;
    await sync();
    fake
      ..applyWorks = true
      ..armedAnswer = (_) => {};
    await sync();
    expect(wiped, isEmpty);
  });
}
