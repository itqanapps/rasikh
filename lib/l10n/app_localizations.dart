import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// App name.
  ///
  /// In ar, this message translates to:
  /// **'راسخ'**
  String get appTitle;

  /// Bottom navigation tab: today's tasks.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tabToday;

  /// Bottom navigation tab: memorization map and stats.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get tabProgress;

  /// Bottom navigation tab: the active plan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة'**
  String get tabPlan;

  /// Bottom navigation tab: history, settings, export, about.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get tabMore;

  /// Temporary text on the Today tab until it is built.
  ///
  /// In ar, this message translates to:
  /// **'مهام اليوم ستظهر هنا.'**
  String get placeholderToday;

  /// Temporary text on the Progress tab until it is built.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الحفظ والإحصاءات ستظهر هنا.'**
  String get placeholderProgress;

  /// Temporary text on the Plan tab until it is built.
  ///
  /// In ar, this message translates to:
  /// **'ملخّص الخطة ومحرّرها سيظهران هنا.'**
  String get placeholderPlan;

  /// Temporary text on the More tab until it is built.
  ///
  /// In ar, this message translates to:
  /// **'السجلّ والإعدادات والتصدير ستظهر هنا.'**
  String get placeholderMore;

  /// Tooltip of the (i) button that shows or hides a section explanation.
  ///
  /// In ar, this message translates to:
  /// **'شرح'**
  String get infoButtonTooltip;

  /// A list of Quran ranges followed by how many more are not listed.
  ///
  /// In ar, this message translates to:
  /// **'{shown}، و{count, plural, =1{مقطع آخر} =2{مقطعان آخران} few{{countText} مقاطع أخرى} many{{countText} مقطعًا آخر} other{{countText} مقطع آخر}}'**
  String rangesAndMore(String shown, int count, String countText);

  /// The mushaf page of a range. page is already formatted.
  ///
  /// In ar, this message translates to:
  /// **'ص {page}'**
  String pageNote(String page);

  /// The mushaf pages a range spans. Numbers are already formatted.
  ///
  /// In ar, this message translates to:
  /// **'ص {from}–{to}'**
  String pageSpanNote(String from, String to);

  /// An amount of pages; text is the formatted number (may be fractional, e.g. 1.5).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة واحدة} =2{صفحتان} few{{text} صفحات} many{{text} صفحة} other{{text} صفحة}}'**
  String pageCount(num count, String text);

  /// A number of ayahs; text is the formatted number.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آية واحدة} =2{آيتان} few{{text} آيات} many{{text} آية} other{{text} آية}}'**
  String ayahCount(int count, String text);

  /// intl DateFormat pattern for the short weekday label in the day strip. Do not translate the letters, only pick a pattern.
  ///
  /// In ar, this message translates to:
  /// **'EEEEE'**
  String get weekdayShortPattern;

  /// Name of a Hijri month (1..12).
  ///
  /// In ar, this message translates to:
  /// **'{month, select, 1{محرم} 2{صفر} 3{ربيع الأول} 4{ربيع الآخر} 5{جمادى الأولى} 6{جمادى الآخرة} 7{رجب} 8{شعبان} 9{رمضان} 10{شوال} 11{ذو القعدة} 12{ذو الحجة} other{}}'**
  String hijriMonth(String month);

  /// A date: day number, month name, year.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month} {year}'**
  String dayMonthYear(String day, String month, String year);

  /// A date without year.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month}'**
  String dayMonth(String day, String month);

  /// The same day in two calendars, prominent first.
  ///
  /// In ar, this message translates to:
  /// **'{first}، {second}'**
  String twoDates(String first, String second);

  /// A date with its weekday name.
  ///
  /// In ar, this message translates to:
  /// **'{weekday} {date}'**
  String weekdayDate(String weekday, String date);

  /// Separator between items of a list, with its trailing space.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// Accessibility label of the + button of a number stepper.
  ///
  /// In ar, this message translates to:
  /// **'زيادة'**
  String get stepperIncrease;

  /// Accessibility label of the − button of a number stepper.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص'**
  String get stepperDecrease;

  /// Range picker mode: a surah and ayah numbers.
  ///
  /// In ar, this message translates to:
  /// **'بالآيات'**
  String get rangeByAyahs;

  /// Range picker mode: mushaf pages.
  ///
  /// In ar, this message translates to:
  /// **'بالصفحات'**
  String get rangeByPages;

  /// Label of the surah selector in the range picker.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get rangeSurah;

  /// Range picker: first ayah.
  ///
  /// In ar, this message translates to:
  /// **'من آية'**
  String get rangeFromAyah;

  /// Range picker: last ayah.
  ///
  /// In ar, this message translates to:
  /// **'إلى آية'**
  String get rangeToAyah;

  /// Range picker: first page.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة'**
  String get rangeFromPage;

  /// Range picker: last page.
  ///
  /// In ar, this message translates to:
  /// **'إلى صفحة'**
  String get rangeToPage;

  /// Quick choice: reset to the suggested range.
  ///
  /// In ar, this message translates to:
  /// **'كما اقتُرح'**
  String get rangeAsSuggested;

  /// Quick choice: half of the suggested range.
  ///
  /// In ar, this message translates to:
  /// **'نصفه'**
  String get rangeHalf;

  /// Quick choice: a bit more than the suggestion.
  ///
  /// In ar, this message translates to:
  /// **'أكثر قليلًا'**
  String get rangeMore;

  /// Hint of the search field in the surah list.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم السورة أو رقمها'**
  String get surahSearchHint;

  /// Generic save button.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// Generic cancel button.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
