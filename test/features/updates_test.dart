import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/services/updates/update_source.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';
import '../helpers/fake_update_source.dart';
import 'today_fixture.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<AppDatabase> seeded() async {
    final db = memoryDatabase();
    await seedStarter(db);
    return db;
  }

  Future<void> openMore(WidgetTester tester) =>
      tap(tester, find.text('المزيد').last);

  testWidgets('a new version is offered on start; remind me later', (
    tester,
  ) async {
    final db = await seeded();
    final source = FakeUpdateSource(available);
    await pumpApp(
      tester,
      db,
      overrides: [updateSourceProvider.overrideWithValue(source)],
    );
    expect(find.text('إصدار جديد متاح'), findsOneWidget);
    expect(find.text('الإصدار 0.2.0'), findsOneWidget);
    expect(find.text('Faster map'), findsOneWidget);
    expect(source.checks, [false]);

    await tap(tester, find.text('ذكّرني لاحقًا'));
    expect(find.text('إصدار جديد متاح'), findsNothing);
    final s = await SettingsRepository(db).load();
    expect(s.updateRemindAfter, isNotNull);
    expect(s.updateLastCheck, isNotNull);
  });

  testWidgets('update now starts the update', (tester) async {
    final source = FakeUpdateSource(available);
    await pumpApp(
      tester,
      await seeded(),
      overrides: [updateSourceProvider.overrideWithValue(source)],
    );
    await tap(tester, find.text('التحديث الآن'));
    expect(source.updates, 1);
    expect(find.text('جارٍ تنزيل التحديث…'), findsOneWidget);
  });

  testWidgets('a failed install says why and where else to get it', (
    tester,
  ) async {
    final source = FakeUpdateSource(available)
      ..updateFailure = UpdateFailure.fromCode('INSTALLATION_FAILURE');
    await pumpApp(
      tester,
      await seeded(),
      overrides: [updateSourceProvider.overrideWithValue(source)],
    );
    await tap(tester, find.text('التحديث الآن'));
    expect(source.updates, 1);
    expect(
      find.text(
        'تعذّر تثبيت التحديث. يمكنك تثبيته من رسالة دعوة المختبِرين '
        'أو من تطبيق App Tester.',
      ),
      findsOneWidget,
    );
  });

  testWidgets("skip and don't ask again are stored and undone in Settings", (
    tester,
  ) async {
    final db = await seeded();
    final source = FakeUpdateSource(available);
    await pumpApp(
      tester,
      db,
      overrides: [updateSourceProvider.overrideWithValue(source)],
    );
    await tap(tester, find.text('تخطّي هذا الإصدار'));
    expect((await SettingsRepository(db).load()).updateSkipped, '0.2.0+3');

    await openMore(tester);
    await tester.scrollUntilVisible(find.text('التحديثات'), 200);
    expect(find.text('الإصدار المتجاوز: 0.2.0'), findsOneWidget);
    await tap(tester, find.text('إظهاره مجددًا'));
    expect((await SettingsRepository(db).load()).updateSkipped, isNull);
    expect(find.text('الإصدار المتجاوز: 0.2.0'), findsNothing);

    // A manual check shows the prompt; «don't ask again» turns prompts off.
    await tap(tester, find.text('البحث عن تحديث الآن'));
    expect(source.checks.last, isTrue);
    await tap(tester, find.text('لا تسألني مجددًا'));
    expect(
      find.text('أُوقف التنبيه بالتحديثات. يمكنك تشغيله من الإعدادات.'),
      findsOneWidget,
    );
    expect((await SettingsRepository(db).load()).updatePrompts, isFalse);

    // The switch turns them back on.
    await tap(tester, find.text('التنبيه بالتحديثات'));
    expect((await SettingsRepository(db).load()).updatePrompts, isTrue);

    source.result = const UpdateCheck(UpdateCheckStatus.upToDate);
    await tap(tester, find.text('البحث عن تحديث الآن'));
    expect(find.text('لديك أحدث إصدار.'), findsOneWidget);
  });

  testWidgets('no prompt when prompts are off or during setup', (tester) async {
    final db = await seeded();
    await SettingsRepository(db).set(SettingKeys.updatePrompts, false);
    final source = FakeUpdateSource(available);
    await pumpApp(
      tester,
      db,
      overrides: [updateSourceProvider.overrideWithValue(source)],
    );
    expect(find.text('إصدار جديد متاح'), findsNothing);

    final fresh = memoryDatabase();
    await pumpApp(
      tester,
      fresh,
      overrides: [updateSourceProvider.overrideWithValue(source)],
    );
    expect(find.text('ابدأ الإعداد'), findsOneWidget);
    expect(find.text('إصدار جديد متاح'), findsNothing);
    expect(source.checks, isEmpty);
  });

  testWidgets('store builds have no Updates section', (tester) async {
    await pumpApp(tester, await seeded());
    await openMore(tester);
    await tester.scrollUntilVisible(find.text('عن راسخ'), 200);
    expect(find.text('التحديثات'), findsNothing);
    expect(find.text('إصدار جديد متاح'), findsNothing);
  });
}
