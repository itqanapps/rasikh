import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/data/events_repository.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/features/onboarding/onboarding_screen.dart';
import 'package:rasikh/features/today/today_controller.dart';
import 'package:rasikh/features/widgets/widget_bridge.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../data/test_db.dart';
import '../../helpers/app.dart';
import '../../helpers/fake_home_widget.dart';
import '../today_fixture.dart';

void main() {
  Map<String, Object?> last(FakeHomeWidget w) =>
      jsonDecode(w.saved.last) as Map<String, Object?>;

  Map<String, Object?> today(FakeHomeWidget w) =>
      (last(w)['days']! as List).first as Map<String, Object?>;

  testWidgets('writes a snapshot on start and after changes', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final widget = FakeHomeWidget();
    await pumpApp(
      tester,
      db,
      overrides: [homeWidgetProvider.overrideWithValue(widget)],
    );
    expect(widget.saved, isNotEmpty);
    expect(today(widget)['count'], '٣');
    final writes = widget.saved.length;

    // A recorded task.
    await EventsRepository(db).add(
      Memorized(
        id: 'x',
        date: testToday,
        createdAt: DateTime.utc(2026, 12, 19),
        range: span(2, 1, 2, 5),
      ),
    );
    await tester.pumpAndSettle();
    expect(widget.saved.length, writes + 1);
    expect(today(widget)['count'], '٢');

    // A shown setting.
    await SettingsRepository(db).set(SettingKeys.digits, DigitStyle.western);
    await tester.pumpAndSettle();
    expect(today(widget)['count'], '2');

    await SettingsRepository(db).set(SettingKeys.widgetDynamicColors, true);
    await tester.pumpAndSettle();
    expect(last(widget)['dynamicColors'], isTrue);

    // An unrelated setting changes nothing shown: no new write.
    final count = widget.saved.length;
    await SettingsRepository(db).set(SettingKeys.estimatedCompletion, true);
    await tester.pumpAndSettle();
    expect(widget.saved.length, count);
  });

  testWidgets('a tap on a day opens Today on that day', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    final widget = FakeHomeWidget()..launch = TodayLaunch(testToday.addDays(1));
    final container = await pumpApp(
      tester,
      db,
      overrides: [homeWidgetProvider.overrideWithValue(widget)],
    );
    expect(container.read(selectedDayProvider), testToday.addDays(1));
  });

  testWidgets('the setup button opens plan setup', (tester) async {
    final db = memoryDatabase();
    await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
    final widget = FakeHomeWidget()..launch = const SetupLaunch();
    await pumpApp(
      tester,
      db,
      overrides: [homeWidgetProvider.overrideWithValue(widget)],
    );
    expect(today(widget)['state'], 'noPlan');
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('wallpaper colors switch in More, only where supported', (
    tester,
  ) async {
    Future<void> openMore() async {
      await tester.tap(find.text('المزيد').last);
      await tester.pumpAndSettle();
    }

    final db = memoryDatabase();
    await seedStarter(db);
    final widget = FakeHomeWidget();
    await pumpApp(
      tester,
      db,
      overrides: [homeWidgetProvider.overrideWithValue(widget)],
    );
    await openMore();
    final row = find.text('ألوان الأداة من الخلفية');
    expect(row, findsOneWidget);
    final settings = await SettingsRepository(db).load();
    expect(settings.widgetDynamicColors, isFalse);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect((await SettingsRepository(db).load()).widgetDynamicColors, isTrue);
    expect(last(widget)['dynamicColors'], isTrue);
  });

  testWidgets('no wallpaper colors switch below Android 12', (tester) async {
    final db = memoryDatabase();
    await seedStarter(db);
    await pumpApp(
      tester,
      db,
      overrides: [
        homeWidgetProvider.overrideWithValue(
          FakeHomeWidget(dynamicColors: false),
        ),
      ],
    );
    await tester.tap(find.text('المزيد').last);
    await tester.pumpAndSettle();
    expect(find.text('ألوان الأداة من الخلفية'), findsNothing);
    expect(find.byType(Switch), findsWidgets);
  });
}
