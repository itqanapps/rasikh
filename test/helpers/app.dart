import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh/app/app.dart';
import 'package:rasikh/app/clock.dart';
import 'package:rasikh/data/database.dart';
import 'package:rasikh/data/providers.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh_core/rasikh_core.dart';

/// Saturday 19 December 2026.
final testToday = LocalDate(2026, 12, 19);

/// Pumps the whole app on [db] with today fixed to [today], on a tall phone
/// screen so most content is built without scrolling. The app tour is
/// marked as seen unless [tour] is set. [bottomInset] simulates a system
/// navigation bar of that height (logical pixels) drawn over the app.
Future<ProviderContainer> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  LocalDate? today,
  List<Override> overrides = const [],
  bool tour = false,
  double bottomInset = 0,
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = const Size(400 * 2, 1400 * 2)
    ..padding = FakeViewPadding(bottom: bottomInset * 2)
    ..viewPadding = FakeViewPadding(bottom: bottomInset * 2);
  addTearDown(tester.view.reset);
  // The app tour would cover the screen; only its own tests show it.
  if (!tour) await SettingsRepository(db).set(SettingKeys.tourSeen, true);
  final settings = await SettingsRepository(db).load();
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(settings),
      todayProvider.overrideWithValue(today ?? testToday),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const RasikhApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
