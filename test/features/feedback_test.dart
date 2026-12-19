import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/services/diagnostics/device_info.dart';
import 'package:rasikh/services/diagnostics/error_log.dart';
import 'package:rasikh/services/diagnostics/text_store.dart';
import 'package:rasikh/services/feedback/feedback_sender.dart';

import '../data/test_db.dart';
import '../helpers/app.dart';
import 'today_fixture.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a report is written, previewed and sent from More', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final log = ErrorLog(MemoryTextStore(), os: 'Android 14 (API 34)');
    await log.record(StateError('boom'), null);
    final sender = FeedbackSender(
      store: MemoryTextStore(),
      errorLog: log,
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    );

    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(
      tester,
      db,
      overrides: [
        feedbackSenderProvider.overrideWithValue(sender),
        errorLogProvider.overrideWithValue(log),
        deviceInfoProvider.overrideWithValue(
          const DeviceInfo(os: 'Android 14 (API 34)', model: 'Pixel'),
        ),
      ],
    );
    await tap(tester, find.text('المزيد').last);
    await tester.scrollUntilVisible(
      find.text('الإبلاغ عن مشكلة أو اقتراح'),
      200,
    );
    await tap(tester, find.text('الإبلاغ عن مشكلة أو اقتراح'));
    // The form does not name the service behind it.
    expect(find.textContaining('GlitchTip'), findsNothing);

    // Send is disabled until there is a message.
    final send = find.widgetWithText(FilledButton, 'إرسال');
    expect(tester.widget<FilledButton>(send).onPressed, isNull);
    await tester.enterText(find.byType(TextField).first, 'الخطة لا تظهر');
    await tester.pump();
    expect(tester.widget<FilledButton>(send).onPressed, isNotNull);

    // An invalid email blocks sending.
    await tester.enterText(find.byType(TextField).last, 'not-an-email');
    await tester.pump();
    expect(find.text('تحقّق من عنوان البريد'), findsOneWidget);
    expect(tester.widget<FilledButton>(send).onPressed, isNull);
    await tester.enterText(find.byType(TextField).last, 'me@example.com');
    await tester.pump();

    // The log is off by default; the preview shows exactly what is sent.
    expect(find.text('يساعدنا على معرفة سبب المشكلة'), findsOneWidget);
    expect(find.textContaining('الأخطاء المسجّلة'), findsNothing);
    await tap(tester, find.text('عرض ما سيُرسل'));
    expect(find.textContaining('Bug: الخطة لا تظهر'), findsOneWidget);
    expect(find.textContaining('Bad state: boom'), findsNothing);
    await tap(tester, find.byType(Switch));
    expect(find.textContaining('Bad state: boom'), findsOneWidget);
    expect(requests, isEmpty);

    await tap(tester, find.text('عرض ما سيُرسل'));
    await tap(tester, send);
    expect(requests, hasLength(1));
    final body = requests.single.body;
    expect(body, contains('Bug: الخطة لا تظهر'));
    expect(body, contains('me@example.com'));
    expect(body, contains('Bad state: boom'));
    expect(find.text('وصلت رسالتك، شكرًا لك.'), findsOneWidget);
    expect(find.text('عرض ما سيُرسل'), findsNothing);
    // Delivered entries leave the device's log.
    expect(await log.entries(), isEmpty);
  });

  testWidgets('the log switch works with an empty log', (tester) async {
    final requests = <http.Request>[];
    final sender = FeedbackSender(
      store: MemoryTextStore(),
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    );
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(
      tester,
      db,
      overrides: [
        feedbackSenderProvider.overrideWithValue(sender),
        errorLogProvider.overrideWithValue(ErrorLog(MemoryTextStore())),
      ],
    );
    await tap(tester, find.text('المزيد').last);
    await tester.scrollUntilVisible(
      find.text('الإبلاغ عن مشكلة أو اقتراح'),
      200,
    );
    await tap(tester, find.text('الإبلاغ عن مشكلة أو اقتراح'));
    expect(find.textContaining('لا أخطاء'), findsNothing);
    expect(find.textContaining('الأخطاء المسجّلة'), findsNothing);

    final toggle = find.byType(Switch);
    expect(tester.widget<Switch>(toggle).onChanged, isNotNull);
    expect(tester.widget<Switch>(toggle).value, isFalse);
    await tap(tester, toggle);
    expect(tester.widget<Switch>(toggle).value, isTrue);

    await tester.enterText(find.byType(TextField).first, 'ملاحظة');
    await tap(tester, find.text('عرض ما سيُرسل'));
    expect(find.textContaining('error_log'), findsNothing);
    await tap(tester, find.text('عرض ما سيُرسل'));
    await tap(tester, find.widgetWithText(FilledButton, 'إرسال'));
    expect(requests, hasLength(1));
    expect(requests.single.body, isNot(contains('error_log')));
    expect(find.text('وصلت رسالتك، شكرًا لك.'), findsOneWidget);
  });

  testWidgets('offline reports are saved for later', (tester) async {
    final sender = FeedbackSender(
      store: MemoryTextStore(),
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(
      tester,
      db,
      overrides: [feedbackSenderProvider.overrideWithValue(sender)],
    );
    await tap(tester, find.text('المزيد').last);
    await tester.scrollUntilVisible(find.text('عن راسخ'), 200);
    await tap(tester, find.text('عن راسخ'));
    await tester.scrollUntilVisible(
      find.text('الإبلاغ عن مشكلة أو اقتراح'),
      200,
    );
    await tap(tester, find.text('الإبلاغ عن مشكلة أو اقتراح'));
    await tap(tester, find.text('اقتراح'));
    await tester.enterText(find.byType(TextField).first, 'فكرة');
    await tap(tester, find.widgetWithText(FilledButton, 'إرسال'));
    expect(
      find.text('حُفظت رسالتك، وستُرسل حين يتوفّر الاتصال.'),
      findsOneWidget,
    );
    expect(await sender.pendingCount(), 1);
  });
}
