import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/features/onboarding/onboarding_controller.dart';
import 'package:rasikh/app/clock.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/providers.dart';
import 'package:rasikh/features/today/widgets/reminder_note.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/services/notifications.dart';

import '../data/test_db.dart';
import '../features/today_fixture.dart';
import '../helpers/app.dart';
import '../helpers/fake_reminders.dart';
import '../helpers/memory_log.dart';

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
    await tap(tester, find.text('إعدادات الإشعارات'));
    expect(fake.notificationSettingsOpened, 1);

    // Coming back after allowing them in the system settings.
    fake.systemAllows = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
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

  testWidgets('setup finishes when the permission prompt never answers', (
    tester,
  ) async {
    final log = attachMemoryLog();
    final db = memoryDatabase();
    final fake = FakeReminders()..permission = PermissionBehavior.hang;
    await pumpWith(tester, db, fake);
    await tap(tester, find.text('ابدأ الإعداد'));
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.text('تخطَّ').last);
    }
    await tester.tap(find.text('ابدأ').last);
    await tester.pump();
    // Waiting: the buttons are disabled meanwhile.
    expect(find.text('ورد اليوم'), findsNothing);

    await tester.pump(OnboardingController.permissionTimeout);
    await tester.pumpAndSettle();
    expect(find.text('ورد اليوم'), findsOneWidget);
    final settings = await SettingsRepository(db).load();
    expect(settings.onboardingDone, isTrue);
    // No clear answer: the reminder stays on.
    expect(settings.notificationsEnabled, isTrue);
    final entries = await log.entries();
    expect(entries.single.source, 'setup.permission');
    expect(entries.single.error, contains('CallTimeout'));
  });

  testWidgets('setup finishes when the permission request fails', (
    tester,
  ) async {
    final log = attachMemoryLog();
    final db = memoryDatabase();
    final fake = FakeReminders()..permission = PermissionBehavior.fail;
    await pumpWith(tester, db, fake);
    await tap(tester, find.text('ابدأ الإعداد'));
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.text('تخطَّ').last);
    }
    await tap(tester, find.text('ابدأ').last);

    expect(find.text('ورد اليوم'), findsOneWidget);
    expect((await SettingsRepository(db).load()).onboardingDone, isTrue);
    expect((await log.entries()).single.error, contains('permission'));
  });

  testWidgets('the reminder switch in setup never stays busy', (tester) async {
    final db = memoryDatabase();
    final fake = FakeReminders()..permission = PermissionBehavior.hang;
    await pumpWith(tester, db, fake);
    await tap(tester, find.text('ابدأ الإعداد'));
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.text('تخطَّ').last);
    }
    await tap(tester, find.byType(Switch));
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pump(OnboardingController.permissionTimeout);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('settings note when scheduling fails', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpWith(tester, db, FakeReminders()..applyWorks = false);
    await tap(tester, find.text('المزيد').last);
    expect(find.textContaining('تعذّر ضبط التذكير'), findsOneWidget);
  });

  testWidgets('settings sends a test notification', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final fake = await pumpWith(tester, db, FakeReminders());
    await tap(tester, find.text('المزيد').last);
    await tap(tester, find.text('إرسال إشعار تجريبي'));

    final test = fake.tests.single;
    expect(test.title, 'راسخ: إشعار تجريبي');
    expect(test.laterBody, contains('المجدول'));
    expect(find.textContaining('أُرسل إشعار تجريبي'), findsOneWidget);
  });

  testWidgets('settings help opens the system settings', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final fake = await pumpWith(tester, db, FakeReminders());
    await tap(tester, find.text('المزيد').last);
    await tap(tester, find.text('لا يصل التذكير؟'));
    await tap(tester, find.text('إعدادات التطبيق'));
    expect(fake.appSettingsOpened, 1);
  });

  testWidgets('settings hint when the app is restricted in the background', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final fake = await pumpWith(
      tester,
      db,
      FakeReminders()..backgroundRestricted = true,
    );
    await tap(tester, find.text('المزيد').last);
    expect(find.textContaining('يقيّد عمل راسخ'), findsOneWidget);
    await tap(tester, find.text('إعدادات التطبيق'));
    expect(fake.appSettingsOpened, 1);
  });

  testWidgets('reminders are scheduled again on resume', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final fake = await pumpWith(tester, db, FakeReminders());
    final before = fake.applied.length;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(fake.applied.length, before + 1);
  });

  testWidgets('a note on Today when the system wiped the reminders', (
    tester,
  ) async {
    final log = attachMemoryLog();
    final db = memoryDatabase();
    await seedStarter(db);
    await SettingsRepository(db).set(SettingKeys.notificationsEnabled, true);
    var now = DateTime(2026, 12, 19, 9);
    final fake = FakeReminders();
    final container = await pumpApp(
      tester,
      db,
      overrides: [
        reminderServiceProvider.overrideWithValue(fake),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    const note = 'قد يكون هاتفك يوقف تذكيرات راسخ.';
    Future<void> resume() async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    expect(find.text(note), findsNothing);
    fake.armedAnswer = (_) => {};
    await resume();
    expect(find.text(note), findsOneWidget);
    expect((await log.entries()).single.source, 'reminders.wiped');
    expect(fake.applied.last.reminders, isNotEmpty);

    // Dismissed: not again for a week, even if detected again.
    await tap(
      tester,
      find.descendant(
        of: find.byType(ReminderWipedNote),
        matching: find.byIcon(Icons.close),
      ),
    );
    expect(find.text(note), findsNothing);
    expect(container.read(settingsProvider).reminderNoteDismissedAt, isNotNull);
    await resume();
    expect(find.text(note), findsNothing);

    now = now.add(const Duration(days: 8));
    await resume();
    expect(find.text(note), findsOneWidget);
    await tap(tester, find.text('ماذا أفعل؟'));
    expect(find.text('لا يصل التذكير؟'), findsOneWidget);
    expect(container.read(settingsProvider).reminderWipedAt, isNull);
  });
}
