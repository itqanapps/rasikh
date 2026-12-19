import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/clock.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/services/notifications.dart';
import 'package:rasikh/services/reminder_schedule.dart';

import '../data/test_db.dart';
import '../features/today_fixture.dart';
import '../helpers/app.dart';

/// Records what the app asks of the system.
class FakeReminders implements ReminderService {
  FakeReminders({this.grant = true});

  bool grant;
  bool systemAllows = true;
  int requests = 0;
  final applied = <ReminderSchedule>[];

  @override
  Future<bool> requestPermission() async {
    requests++;
    systemAllows = grant;
    return grant;
  }

  @override
  Future<bool> allowed() async => systemAllows;

  @override
  Future<void> apply(ReminderSchedule schedule) async => applied.add(schedule);
}

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<FakeReminders> pumpWith(
    WidgetTester tester,
    db,
    FakeReminders fake,
  ) async {
    await pumpApp(
      tester,
      db,
      overrides: [
        reminderServiceProvider.overrideWithValue(fake),
        // Morning of the fixed test day, before the reminder time.
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 9)),
      ],
    );
    return fake;
  }

  testWidgets('reminders follow the plan and the settings', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final fake = await pumpWith(tester, db, FakeReminders());

    expect(fake.applied, isNotEmpty);
    final reminders = fake.applied.last.reminders;
    expect(reminders, isNotEmpty);
    expect(reminders.length, lessThanOrEqualTo(14));
    expect(reminders.first.body, startsWith('حفظ: '));

    // Turning reminders off clears them.
    await tap(tester, find.text('المزيد').last);
    await tap(tester, find.text('ذكّرني كل يوم'));
    expect(fake.applied.last.reminders, isEmpty);
  });

  testWidgets('a denied permission keeps the reminder off', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await SettingsRepository(db).set(SettingKeys.notificationsEnabled, false);
    final fake = await pumpWith(tester, db, FakeReminders(grant: false));

    await tap(tester, find.text('المزيد').last);
    await tap(tester, find.text('ذكّرني كل يوم'));
    expect(fake.requests, 1);
    expect((await SettingsRepository(db).load()).notificationsEnabled, isFalse);
    expect(find.textContaining('لم يُسمح بالإشعارات'), findsOneWidget);

    fake.grant = true;
    await tap(tester, find.text('ذكّرني كل يوم'));
    expect((await SettingsRepository(db).load()).notificationsEnabled, isTrue);
  });

  testWidgets('settings note when the system blocks notifications', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final fake = FakeReminders()..systemAllows = false;
    await pumpWith(tester, db, fake);

    await tap(tester, find.text('المزيد').last);
    expect(find.textContaining('متوقفة لراسخ'), findsOneWidget);
    await tap(tester, find.text('السماح'));
    expect(fake.requests, 1);
    expect(find.textContaining('متوقفة لراسخ'), findsNothing);
  });

  testWidgets('setup asks for permission and stores a denial as off', (
    tester,
  ) async {
    final db = memoryDatabase();
    final fake = await pumpWith(tester, db, FakeReminders(grant: false));
    await tap(tester, find.text('ابدأ الإعداد'));
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.text('تخطَّ').last);
    }
    expect(find.textContaining('سيطلب الجهاز إذنًا'), findsOneWidget);
    await tap(tester, find.text('ابدأ').last);

    expect(fake.requests, 1);
    expect((await SettingsRepository(db).load()).notificationsEnabled, isFalse);
  });
}
