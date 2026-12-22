import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/features/progress/progress_view.dart';
import 'package:rasikh/features/today/today_view.dart';
import 'package:rasikh/features/widgets/widget_progress.dart';
import 'package:rasikh/features/widgets/widget_snapshot.dart';
import 'package:rasikh/l10n/app_localizations.dart';
import 'package:rasikh/shared/format/digits.dart';
import 'package:rasikh/shared/format/ranges.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../helpers/app.dart';
import '../today_fixture.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final created = LocalDate(2026, 12, 1);
  final plan = PlanPreset.starter.build(id: 'p', name: 'p', createdAt: created);
  final t = DateTime.utc(2026, 12, 1);
  final events = <Event>[
    Imported(
      id: 'i1',
      date: created,
      createdAt: t,
      range: madaniLayout.unitRange(QuranDivision.juz, 30),
      strength: Strength.solid,
    ),
    Imported(
      id: 'i2',
      date: created,
      createdAt: t,
      range: madaniLayout.unitRange(QuranDivision.juz, 29),
      strength: Strength.weak,
    ),
    Memorized(
      id: 'm1',
      date: testToday.addDays(-1),
      createdAt: t,
      range: span(2, 1, 2, 20),
    ),
  ];

  final english = const AppSettings()
      .copyWith(SettingKeys.language, AppLanguage.en)
      .copyWith(SettingKeys.digits, DigitStyle.western);

  Map<String, Object?> progress(
    ProgressView view, {
    AppSettings settings = const AppSettings(),
  }) => buildWidgetProgress(
    view: view,
    settings: settings,
    l10n: lookupAppLocalizations(Locale(settings.language.name)),
  );

  List<Map<String, Object?>> states(Map<String, Object?> p) =>
      (p['states']! as List).cast<Map<String, Object?>>();

  ProgressView view([List<Event>? log]) =>
      ProgressView(today: testToday, plan: plan, events: log ?? events);

  test('pages per state are the Stats numbers, in Stats order', () {
    final v = view();
    final p = progress(v);
    final fmt = RangeFormatter(
      lookupAppLocalizations(const Locale('ar')),
      DigitStyle.arabicIndic,
    );
    expect(p['empty'], isFalse);
    expect(states(p).map((s) => s['state']), [
      'established',
      'consolidating',
      'due',
      'notStarted',
    ]);
    for (final (i, s) in widgetProgressOrder.indexed) {
      expect(v.pagesIn(s), greaterThan(0), reason: '$s');
      expect(states(p)[i]['pages'], v.pagesIn(s));
      expect(states(p)[i]['text'], fmt.pageCount(v.pagesIn(s)));
    }
    expect(states(p).map((s) => s['label']), [
      'راسخ',
      'قيد التثبيت',
      'يحتاج مراجعة',
      'لم يبدأ',
    ]);
    final share = formatDecimal(v.memorizedShare * 100, DigitStyle.arabicIndic);
    expect(p['percent'], '$share٪');
    final pages = formatDecimal(
      roundPagesForDisplay(v.memorizedPages),
      DigitStyle.arabicIndic,
    );
    expect(p['pages'], '$pages من ٦٠٤ صفحات');
    expect(p['share'], 'من المصحف');
    expect(p['shareMemorized'], 'من المصحف محفوظ');
    expect(
      p['description'],
      'حال المحفوظ: راسخ ${states(p)[0]['text']}، '
      'قيد التثبيت ${states(p)[1]['text']}، '
      'يحتاج مراجعة ${states(p)[2]['text']}، '
      'لم يبدأ ${states(p)[3]['text']}',
    );
  });

  test('percent text follows the digit setting', () {
    final whole = view([
      Imported(
        id: 'i',
        date: created,
        createdAt: t,
        range: AyahRange(1, Quran.ayahCount),
        strength: Strength.solid,
      ),
    ]);
    expect(progress(whole)['percent'], '١٠٠٪');
    final western = const AppSettings().copyWith(
      SettingKeys.digits,
      DigitStyle.western,
    );
    expect(progress(whole, settings: western)['percent'], '100٪');
    expect(progress(whole, settings: western)['pages'], '604 من 604 صفحات');
    final v = view();
    final arabic = progress(v)['percent']! as String;
    expect(arabic, matches(RegExp(r'^[٠-٩]+(٫[٠-٩])?٪$')));
    expect(
      progress(v, settings: western)['percent'],
      matches(RegExp(r'^\d+(\.\d)?٪$')),
    );
  });

  test('English: labels, percent and pages', () {
    final v = view();
    final p = progress(v, settings: english);
    expect(states(p).map((s) => s['label']), [
      'Rasikh',
      'Consolidating',
      'Needs revision',
      'Not started',
    ]);
    expect(p['title'], 'Progress');
    expect(p['percent'], matches(RegExp(r'^\d+(\.\d)?%$')));
    expect(p['pages'], endsWith(' of 604 pages'));
    expect(p['share'], 'of the mushaf');
    expect(p['action'], 'Mark memorized');
    expect(p['description'], startsWith('State of your memorization: Rasikh '));
    expect((p['description']! as String).split(', '), hasLength(4));
  });

  test('nothing memorized: empty, zero percent, all pages not started', () {
    final p = progress(view(const []));
    expect(p['empty'], isTrue);
    expect(p['percent'], '٠٪');
    expect(p['pages'], '٠ من ٦٠٤ صفحات');
    expect(p['description'], 'لا محفوظ بعد');
    expect(p['action'], 'حدّد ما تحفظه');
    expect(p['emptyShort'], 'ليظهر تقدّمك هنا، حدّد ما تحفظه من المصحف.');
    final s = states(p);
    expect(s.last['pages'], closeTo(604, 1e-6));
    expect(s.take(3).every((e) => e['pages'] == 0), isTrue);
  });

  test('the snapshot carries the progress section when given', () {
    final today = TodayView(today: testToday, plan: plan, events: events);
    final settings = const AppSettings();
    final l10n = lookupAppLocalizations(const Locale('ar'));
    final without = buildWidgetSnapshot(
      view: today,
      settings: settings,
      l10n: l10n,
    );
    expect(without.containsKey('progress'), isFalse);
    final with_ = buildWidgetSnapshot(
      view: today,
      settings: settings,
      l10n: l10n,
      progress: view(),
    );
    expect(with_['progress'], progress(view()));
  });
}
