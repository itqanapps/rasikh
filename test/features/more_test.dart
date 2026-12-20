import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/app_info.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/plan_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/features/backup/backup_files.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';
import 'today_fixture.dart';

/// In-memory stand-in for the system file dialogs.
class FakeBackupFiles implements BackupFiles {
  final saved = <String, Uint8List>{};
  Uint8List? toOpen;

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    saved[fileName] = bytes;
    return true;
  }

  @override
  Future<Uint8List?> open() async => toOpen;
}

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openMore(WidgetTester tester) =>
      tap(tester, find.text('المزيد').last);

  Future<FakeBackupFiles> pumpWithFiles(WidgetTester tester, db) async {
    final files = FakeBackupFiles();
    await pumpApp(
      tester,
      db,
      overrides: [backupFilesProvider.overrideWithValue(files)],
    );
    return files;
  }

  testWidgets('settings changes persist', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openMore(tester);

    await tap(tester, find.text('123'));
    await tap(tester, find.text('داكن'));
    await tap(tester, find.text('كلاهما'));
    await tap(tester, find.text('الميلادي'));
    await tap(tester, find.text('ضبط التاريخ الهجري'));
    await tap(tester, find.bySemanticsLabel('زيادة'));
    await tap(tester, find.text('تم'));
    await tap(tester, find.text('بداية الأسبوع'));
    await tap(tester, find.text('السبت'));
    await tap(tester, find.byType(Switch).first);

    final s = await SettingsRepository(db).load();
    expect(s.digits, DigitStyle.western);
    expect(s.themeMode, ThemeMode.dark);
    expect(s.calendarDisplay, CalendarDisplay.both);
    expect(s.primaryCalendar, CalendarSystem.gregorian);
    expect(s.hijriOffset, 1);
    expect(s.weekStart, DateTime.saturday);
    expect(s.estimatedCompletion, isTrue);
    expect(find.text('المدينة (604 صفحة)'), findsOneWidget);

    await tap(tester, find.text('ذكّرني كل يوم'));
    expect((await SettingsRepository(db).load()).notificationsEnabled, isFalse);
    expect(find.text('الوقت'), findsNothing);

    await tap(tester, find.text('اللغة'));
    await tap(tester, find.text('English'));
    expect((await SettingsRepository(db).load()).language, AppLanguage.en);
    expect(find.text('Display'), findsOneWidget);
  });

  testWidgets('language switch sets the digits, which stay changeable', (
    tester,
  ) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openMore(tester);
    Future<AppSettings> stored() => SettingsRepository(db).load();

    await tap(tester, find.text('اللغة'));
    await tap(tester, find.text('English'));
    expect((await stored()).digits, DigitStyle.western);

    // Arabic-Indic chosen by hand in English sticks, also when English is
    // picked again.
    await tap(tester, find.text('١٢٣'));
    expect((await stored()).digits, DigitStyle.arabicIndic);
    expect((await stored()).language, AppLanguage.en);
    await tap(tester, find.text('Language'));
    await tap(tester, find.text('English').last);
    expect((await stored()).digits, DigitStyle.arabicIndic);

    await tap(tester, find.text('Language'));
    await tap(tester, find.text('العربية').last);
    final s = await stored();
    expect(s.language, AppLanguage.ar);
    expect(s.digits, DigitStyle.arabicIndic);
  });

  testWidgets('history edits and deletes entries, with undo', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openMore(tester);
    await tap(tester, find.text('السجل'));

    expect(find.text('الجمعة ٩ رجب ١٤٤٨'), findsOneWidget);
    expect(find.text('الفاتحة ٦–٧'), findsOneWidget);
    expect(find.text('النبأ – الناس'), findsOneWidget);

    await tap(tester, find.text('محفوظ سابقًا').first);
    expect(find.text('الفاتحة ٦–٧'), findsNothing);
    expect(find.text('النبأ – الناس'), findsOneWidget);
    await tap(tester, find.text('الكل'));

    await tap(tester, find.byTooltip('خيارات السجل').first);
    await tap(tester, find.text('تعديل المقطع'));
    await tap(tester, find.bySemanticsLabel('إنقاص').last);
    await tap(tester, find.text('حفظ'));
    expect(find.text('الفاتحة ٦'), findsOneWidget);
    final edited = (await EventsRepository(
      db,
    ).all()).firstWhere((e) => e.id == 'm2');
    expect((edited as Memorized).range, span(1, 6, 1, 6));

    await tap(tester, find.byTooltip('خيارات السجل').first);
    await tap(tester, find.text('حذف'));
    expect(find.text('الفاتحة ٦'), findsNothing);
    expect(await EventsRepository(db).all(), hasLength(2));
    await tap(tester, find.text('تراجع'));
    expect(find.text('الفاتحة ٦'), findsOneWidget);
    expect(await EventsRepository(db).all(), hasLength(3));
  });

  testWidgets('export then import restores the data', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final files = await pumpWithFiles(tester, db);
    await openMore(tester);

    await tap(tester, find.text('تصدير إلى ملف JSON'));
    expect(find.text('حُفظ الملف.'), findsOneWidget);
    final exported = files.saved['rasikh-2026-12-19.json']!;
    expect(jsonDecode(utf8.decode(exported))['appVersion'], appVersion);

    // Change the data, then import the export back.
    await EventsRepository(db).delete('m1');
    await SettingsRepository(db).set(SettingKeys.digits, DigitStyle.western);
    files.toOpen = exported;
    await tap(tester, find.text('استيراد من ملف JSON'));
    expect(find.text('استبدال كل بياناتك؟'), findsOneWidget);
    expect(find.textContaining('فيها 3 سجلات وخطة واحدة'), findsOneWidget);
    await tap(tester, find.text('استبدال واستيراد'));

    expect(find.text('استُوردت البيانات.'), findsOneWidget);
    expect(await EventsRepository(db).all(), hasLength(3));
    expect((await PlanRepository(db).active())!.id, 'p');
    expect(
      (await SettingsRepository(db).load()).digits,
      DigitStyle.arabicIndic,
    );
  });

  testWidgets('import shows a message for an invalid file', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final files = await pumpWithFiles(tester, db);
    await openMore(tester);

    files.toOpen = Uint8List.fromList(utf8.encode('{"format": "other"}'));
    await tap(tester, find.text('استيراد من ملف JSON'));
    expect(find.text('لا يمكن استيراد هذا الملف'), findsOneWidget);
    expect(find.text('هذا الملف ليس نسخة من بيانات راسخ.'), findsOneWidget);
    await tap(tester, find.text('تم'));

    files.toOpen = Uint8List.fromList(utf8.encode('not json'));
    await tap(tester, find.text('استيراد من ملف JSON'));
    expect(find.textContaining('الملف ليس بصيغة JSON'), findsOneWidget);
    expect(await EventsRepository(db).all(), hasLength(3));
  });

  testWidgets('about shows the version and licenses', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(tester, db);
    await openMore(tester);
    await tester.scrollUntilVisible(find.text('عن راسخ'), 200);
    await tap(tester, find.text('عن راسخ'));
    expect(find.text('الإصدار $appVersion'), findsOneWidget);
    expect(find.text('https://github.com/itqanapps/rasikh'), findsOneWidget);
    expect(find.text('تراخيص المكتبات'), findsOneWidget);
  });

  test('app version matches pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version: (\S+?)\+(\d+)',
      multiLine: true,
    ).firstMatch(pubspec)!;
    expect(appVersion, match.group(1));
    expect(appBuild, int.parse(match.group(2)!));
    expect(appRelease, '${match.group(1)}+${match.group(2)}');
  });
}
