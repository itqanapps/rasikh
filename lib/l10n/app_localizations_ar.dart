// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'راسخ';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabProgress => 'التقدّم';

  @override
  String get tabPlan => 'الخطة';

  @override
  String get tabMore => 'المزيد';

  @override
  String get placeholderToday => 'مهام اليوم ستظهر هنا.';

  @override
  String get placeholderProgress => 'خريطة الحفظ والإحصاءات ستظهر هنا.';

  @override
  String get placeholderPlan => 'ملخّص الخطة ومحرّرها سيظهران هنا.';

  @override
  String get placeholderMore => 'السجلّ والإعدادات والتصدير ستظهر هنا.';

  @override
  String get infoButtonTooltip => 'شرح';

  @override
  String rangesAndMore(String shown, int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText مقطع آخر',
      many: '$countText مقطعًا آخر',
      few: '$countText مقاطع أخرى',
      two: 'مقطعان آخران',
      one: 'مقطع آخر',
    );
    return '$shown، و$_temp0';
  }

  @override
  String pageNote(String page) {
    return 'ص $page';
  }

  @override
  String pageSpanNote(String from, String to) {
    return 'ص $from–$to';
  }

  @override
  String pageCount(num count, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$text صفحة',
      many: '$text صفحة',
      few: '$text صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
    );
    return '$_temp0';
  }

  @override
  String ayahCount(int count, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$text آية',
      many: '$text آية',
      few: '$text آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get weekdayShortPattern => 'EEEEE';

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'محرم',
      '2': 'صفر',
      '3': 'ربيع الأول',
      '4': 'ربيع الآخر',
      '5': 'جمادى الأولى',
      '6': 'جمادى الآخرة',
      '7': 'رجب',
      '8': 'شعبان',
      '9': 'رمضان',
      '10': 'شوال',
      '11': 'ذو القعدة',
      '12': 'ذو الحجة',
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
    return '$first، $second';
  }

  @override
  String weekdayDate(String weekday, String date) {
    return '$weekday $date';
  }

  @override
  String get listSeparator => '، ';

  @override
  String get stepperIncrease => 'زيادة';

  @override
  String get stepperDecrease => 'إنقاص';

  @override
  String get rangeByAyahs => 'بالآيات';

  @override
  String get rangeByPages => 'بالصفحات';

  @override
  String get rangeSurah => 'السورة';

  @override
  String get rangeFromAyah => 'من آية';

  @override
  String get rangeToAyah => 'إلى آية';

  @override
  String get rangeFromPage => 'من صفحة';

  @override
  String get rangeToPage => 'إلى صفحة';

  @override
  String get rangeAsSuggested => 'كما اقتُرح';

  @override
  String get rangeHalf => 'نصفه';

  @override
  String get rangeMore => 'أكثر قليلًا';

  @override
  String get surahSearchHint => 'ابحث باسم السورة أو رقمها';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';
}
