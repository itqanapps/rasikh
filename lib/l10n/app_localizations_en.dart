// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rasikh';

  @override
  String get tabToday => 'Today';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabMore => 'More';

  @override
  String get placeholderToday => 'Today\'s tasks will appear here.';

  @override
  String get placeholderProgress =>
      'The memorization map and stats will appear here.';

  @override
  String get placeholderPlan => 'The plan summary and editor will appear here.';

  @override
  String get placeholderMore =>
      'History, settings and export will appear here.';

  @override
  String get infoButtonTooltip => 'Explain';

  @override
  String rangesAndMore(String shown, int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText more ranges',
      one: '1 more range',
    );
    return '$shown, and $_temp0';
  }

  @override
  String pageNote(String page) {
    return 'p. $page';
  }

  @override
  String pageSpanNote(String from, String to) {
    return 'pp. $from–$to';
  }

  @override
  String pageCount(num count, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$text pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String ayahCount(int count, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$text ayahs',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String get weekdayShortPattern => 'EEE';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Muharram',
      '2': 'Safar',
      '3': 'Rabi\' al-Awwal',
      '4': 'Rabi\' al-Akhir',
      '5': 'Jumada al-Ula',
      '6': 'Jumada al-Akhirah',
      '7': 'Rajab',
      '8': 'Sha\'ban',
      '9': 'Ramadan',
      '10': 'Shawwal',
      '11': 'Dhu al-Qa\'dah',
      '12': 'Dhu al-Hijjah',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dayMonthYear(String day, String month, String year) {
    return '$day $month $year';
  }

  @override
  String dayMonth(String day, String month) {
    return '$day $month';
  }

  @override
  String twoDates(String first, String second) {
    return '$first, $second';
  }

  @override
  String weekdayDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get listSeparator => ', ';

  @override
  String get stepperIncrease => 'Increase';

  @override
  String get stepperDecrease => 'Decrease';

  @override
  String get rangeByAyahs => 'By ayahs';

  @override
  String get rangeByPages => 'By pages';

  @override
  String get rangeSurah => 'Surah';

  @override
  String get rangeFromAyah => 'From ayah';

  @override
  String get rangeToAyah => 'To ayah';

  @override
  String get rangeFromPage => 'From page';

  @override
  String get rangeToPage => 'To page';

  @override
  String get rangeAsSuggested => 'As suggested';

  @override
  String get rangeHalf => 'Half';

  @override
  String get rangeMore => 'A bit more';

  @override
  String get surahSearchHint => 'Search by surah name or number';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';
}
