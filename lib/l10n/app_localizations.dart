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

  /// Task label: new memorization track.
  ///
  /// In ar, this message translates to:
  /// **'حفظ جديد'**
  String get trackNew;

  /// Task label: near revision track (recently memorized).
  ///
  /// In ar, this message translates to:
  /// **'مراجعة قريبة'**
  String get trackNear;

  /// Task label: far revision track (rotation over older material).
  ///
  /// In ar, this message translates to:
  /// **'مراجعة بعيدة'**
  String get trackFar;

  /// The new memorization track inside a sentence.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get trackNameNew;

  /// The near revision track inside a sentence.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة القريبة'**
  String get trackNameNear;

  /// The far revision track inside a sentence.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة البعيدة'**
  String get trackNameFar;

  /// Label of a revision recorded from the memorization map, not part of a day's task.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة حرة'**
  String get eventRevisedFree;

  /// History row label: material imported as already memorized.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ سابقًا'**
  String get eventImported;

  /// History row label: material marked as known but needing revision.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ سابقًا، يحتاج مراجعة'**
  String get eventImportedWeak;

  /// History row label: material marked as not memorized.
  ///
  /// In ar, this message translates to:
  /// **'أُزيل من المحفوظ'**
  String get eventUnmarked;

  /// History row label: a track put off for the day.
  ///
  /// In ar, this message translates to:
  /// **'ليس اليوم: {track}'**
  String eventSkipped(String track);

  /// Tooltip of the Today overflow menu button.
  ///
  /// In ar, this message translates to:
  /// **'خيارات اليوم'**
  String get todayOptions;

  /// Overflow menu: make today a full rest day.
  ///
  /// In ar, this message translates to:
  /// **'راحة كاملة اليوم'**
  String get menuRestFull;

  /// Subtitle of the full rest menu item.
  ///
  /// In ar, this message translates to:
  /// **'لا حفظ ولا مراجعة'**
  String get menuRestFullHint;

  /// Overflow menu: pause new memorization today only.
  ///
  /// In ar, this message translates to:
  /// **'بلا حفظ جديد اليوم'**
  String get menuRestNoNew;

  /// Subtitle of the no-new-memorization menu item.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة مستمرة'**
  String get menuRestNoNewHint;

  /// Overflow menu: undo the rest set for today.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الراحة'**
  String get menuRestUndo;

  /// Overflow menu: record progress by hand.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل حفظ أو مراجعة يدويًا'**
  String get menuLog;

  /// Header above today's tasks.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get todayWird;

  /// How many of today's tasks are left. Numbers are formatted.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ {left} من {total}'**
  String todayRemaining(String left, String total);

  /// Shown next to the header when every task is done.
  ///
  /// In ar, this message translates to:
  /// **'تمّ الكل'**
  String get todayAllDoneShort;

  /// Quiet confirmation when all tasks are done.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل ورد اليوم. بارك الله فيك.'**
  String get todayAllDone;

  /// Today has no tasks (plan exists).
  ///
  /// In ar, this message translates to:
  /// **'لا مهام مقترحة اليوم.'**
  String get todayNothingPlanned;

  /// Hint under the nothing-planned message.
  ///
  /// In ar, this message translates to:
  /// **'حدّد ما تحفظه من «التقدّم»، أو فعّل الحفظ الجديد من «الخطة».'**
  String get todayNothingPlannedHint;

  /// Title when there is no plan.
  ///
  /// In ar, this message translates to:
  /// **'لا خطة بعد'**
  String get todayNoPlan;

  /// Body when there is no plan.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ خطة بسيطة في دقيقة، ويمكنك تعديلها متى شئت.'**
  String get todayNoPlanBody;

  /// Button that opens the first-run setup.
  ///
  /// In ar, this message translates to:
  /// **'إعداد الخطة'**
  String get todaySetUpPlan;

  /// Rest day state title and day strip label.
  ///
  /// In ar, this message translates to:
  /// **'يوم راحة'**
  String get restDayTitle;

  /// Body of the rest day state.
  ///
  /// In ar, this message translates to:
  /// **'لا مهام اليوم. الخطة تنتظرك، ونكمل حين تعود.'**
  String get restDayBody;

  /// Rest day: header of the preview of the next day with tasks. {day} is restTomorrow or a date.
  ///
  /// In ar, this message translates to:
  /// **'التالي: {day}'**
  String restNextUp(String day);

  /// Rest day: the next day with tasks is tomorrow (inside restNextUp).
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get restTomorrow;

  /// Rest day: light button that opens the manual log sheet for today. The day stays a rest day.
  ///
  /// In ar, this message translates to:
  /// **'راجعت شيئًا اليوم؟ سجّله'**
  String get restRecordPrompt;

  /// Rest day: header above what was recorded today.
  ///
  /// In ar, this message translates to:
  /// **'ما سجّلته اليوم'**
  String get restRecorded;

  /// Banner when only new memorization is paused today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم بلا حفظ جديد، والمراجعة مستمرة.'**
  String get restNoNewBanner;

  /// Generic undo button.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// Task action: done as suggested.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get taskDone;

  /// Task action: record a different range.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get taskAdjust;

  /// Task action: put the task off.
  ///
  /// In ar, this message translates to:
  /// **'ليس اليوم'**
  String get taskNotToday;

  /// Why a new memorization task is shown.
  ///
  /// In ar, this message translates to:
  /// **'مقترح'**
  String get taskWhyNew;

  /// Far revision: day of the rotation cycle. Numbers are formatted.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {day} من {length}'**
  String taskWhyFar(String day, String length);

  /// Far revision when the cycle length is unknown.
  ///
  /// In ar, this message translates to:
  /// **'الدورة {cycle}'**
  String taskWhyFarCycle(String cycle);

  /// Near rule material: the last N days the user memorized on.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر يوم حفظ} =2{آخر يومَي حفظ} few{آخر {n} أيام حفظ} other{آخر {n} يوم حفظ}}'**
  String selectorMemDays(int count, String n);

  /// Near rule material: the last N calendar days.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر يوم} =2{آخر يومين} few{آخر {n} أيام} other{آخر {n} يومًا}}'**
  String selectorCalDays(int count, String n);

  /// Near rule material: the last N pages memorized.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آخر صفحة} =2{آخر صفحتين} few{آخر {n} صفحات} other{آخر {n} صفحة}}'**
  String selectorLastPages(int count, String n);

  /// Undo line after "not today". track is e.g. "المراجعة البعيدة".
  ///
  /// In ar, this message translates to:
  /// **'أُجّلت {track} إلى ما بعد اليوم.'**
  String skippedLine(String track);

  /// Title of the not-today confirmation.
  ///
  /// In ar, this message translates to:
  /// **'تأجيل {track}؟'**
  String skipTitle(String track);

  /// Consequence of skipping new memorization.
  ///
  /// In ar, this message translates to:
  /// **'لا بأس. يبدأ اقتراح الغد من حيث توقفت، ولا يتراكم عليك شيء.'**
  String get skipBodyNew;

  /// Consequence of skipping near revision.
  ///
  /// In ar, this message translates to:
  /// **'تبقى هذه الآيات «قيد التثبيت» في الخريطة حتى تراجعها مرة، ثم تنتقل إلى المراجعة البعيدة كالمعتاد.'**
  String get skipBodyNear;

  /// Consequence of skipping far revision with the shift policy.
  ///
  /// In ar, this message translates to:
  /// **'بحسب خطتك (أزِح الجدول): تكمل غدًا من حيث توقفت، وتنتهي الدورة بعد موعدها بيوم.'**
  String get skipBodyFarShift;

  /// Consequence of skipping far revision with the spread policy.
  ///
  /// In ar, this message translates to:
  /// **'بحسب خطتك (وزّع الباقي): تكمل غدًا من حيث توقفت، ويُوزَّع الباقي على ما بقي من أيام الدورة.'**
  String get skipBodyFarSpread;

  /// Consequence of skipping far revision with the skip policy.
  ///
  /// In ar, this message translates to:
  /// **'بحسب خطتك (تخطَّ): يُترك ورد اليوم للدورة القادمة، وتكمل غدًا من موضع الغد.'**
  String get skipBodyFarSkip;

  /// Confirm button of the not-today sheet.
  ///
  /// In ar, this message translates to:
  /// **'نعم، ليس اليوم'**
  String get skipConfirm;

  /// Adjust sheet title for new memorization.
  ///
  /// In ar, this message translates to:
  /// **'ماذا حفظت فعلًا؟'**
  String get adjustTitleNew;

  /// Adjust sheet title for revision.
  ///
  /// In ar, this message translates to:
  /// **'ماذا راجعت فعلًا؟'**
  String get adjustTitleRevision;

  /// Adjust sheet subtitle. range is a Quran range.
  ///
  /// In ar, this message translates to:
  /// **'المقترح كان {range}. سجّل ما أنجزته، قلّ أو كثر.'**
  String adjustSuggested(String range);

  /// Day details kind label for a past day.
  ///
  /// In ar, this message translates to:
  /// **'ما أُنجز'**
  String get dayDone;

  /// Day details kind label for a future day.
  ///
  /// In ar, this message translates to:
  /// **'مخطّط وقابل للتغيير'**
  String get dayPlanned;

  /// Past day with no entries.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل شيء في هذا اليوم.'**
  String get dayEmpty;

  /// Future day with no tasks.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء مقترح لهذا اليوم.'**
  String get dayNothingPlanned;

  /// Future day beyond the projection.
  ///
  /// In ar, this message translates to:
  /// **'لا معاينة لهذا اليوم بعد.'**
  String get dayNoPreview;

  /// Future day action.
  ///
  /// In ar, this message translates to:
  /// **'اجعله يوم راحة'**
  String get dayMakeRest;

  /// Rest day action.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء يوم الراحة'**
  String get dayCancelRest;

  /// Rest day that comes from the plan (e.g. a weekday).
  ///
  /// In ar, this message translates to:
  /// **'يوم راحة بحسب خطتك.'**
  String get dayRestFromPlan;

  /// Past day action: record progress for that day.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get dayAdd;

  /// Button that selects today again.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى اليوم'**
  String get dayBackToToday;

  /// Entry menu: change the range of a record.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المقطع'**
  String get entryEdit;

  /// Entry menu: delete a record.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get entryDelete;

  /// Snack bar after deleting a record.
  ///
  /// In ar, this message translates to:
  /// **'حُذف السجل.'**
  String get entryDeleted;

  /// Tooltip of the entry menu button.
  ///
  /// In ar, this message translates to:
  /// **'خيارات السجل'**
  String get entryMenu;

  /// Manual log sheet title.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل يدوي'**
  String get logTitle;

  /// Manual log type: memorization.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get logMemorized;

  /// Manual log type: revision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get logRevised;

  /// Accessibility label of the day strip.
  ///
  /// In ar, this message translates to:
  /// **'الأيام'**
  String get daysLabel;

  /// Accessibility label of the setup progress dots. Numbers are formatted.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String onboardingStep(String step, String total);

  /// Setup: next step.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get onboardingNext;

  /// Setup: previous step.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get onboardingBack;

  /// Setup: skip this step.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ'**
  String get onboardingSkip;

  /// Setup: last step button.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get onboardingFinish;

  /// Welcome screen tagline.
  ///
  /// In ar, this message translates to:
  /// **'رفيق هادئ لحفظ القرآن ومراجعته. يقترح، ولا يُلزم.'**
  String get welcomeTagline;

  /// Welcome: language choice label.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get welcomeLanguage;

  /// Welcome: start setup.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الإعداد'**
  String get welcomeStart;

  /// Welcome: skip the whole setup.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ الإعداد'**
  String get welcomeSkipSetup;

  /// Welcome: what setup does.
  ///
  /// In ar, this message translates to:
  /// **'بضع أسئلة قصيرة لنقترح عليك خطة. كل خطوة اختيارية، وكل شيء قابل للتعديل لاحقًا.'**
  String get welcomeHint;

  /// Setup step: existing memorization.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تحفظ من قبل؟'**
  String get importTitle;

  /// Setup: existing memorization explanation.
  ///
  /// In ar, this message translates to:
  /// **'حدّد ما تحفظه الآن لندخله في المراجعة. لا حاجة للدقة؛ يمكنك التعديل في أي وقت.'**
  String get importSubtitle;

  /// Setup: pick by juz.
  ///
  /// In ar, this message translates to:
  /// **'بالأجزاء'**
  String get importByJuz;

  /// Setup: pick by surah.
  ///
  /// In ar, this message translates to:
  /// **'بالسور'**
  String get importBySurah;

  /// Setup: open the range picker.
  ///
  /// In ar, this message translates to:
  /// **'تحديد بالصفحات أو بمقطع مخصّص'**
  String get importCustom;

  /// Range picker sheet title in setup.
  ///
  /// In ar, this message translates to:
  /// **'مقطع تحفظه'**
  String get importCustomTitle;

  /// Setup: strength of the imported material.
  ///
  /// In ar, this message translates to:
  /// **'كيف حال ما تحفظه؟'**
  String get importStrengthTitle;

  /// Imported material is known well.
  ///
  /// In ar, this message translates to:
  /// **'متقن'**
  String get importSolid;

  /// What solid means.
  ///
  /// In ar, this message translates to:
  /// **'يدخل المراجعة البعيدة'**
  String get importSolidHint;

  /// Imported material needs revision.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get importWeak;

  /// What weak means.
  ///
  /// In ar, this message translates to:
  /// **'يُعطى أولوية أولًا'**
  String get importWeakHint;

  /// Setup: nothing memorized.
  ///
  /// In ar, this message translates to:
  /// **'لم أحفظ شيئًا بعد'**
  String get importNone;

  /// Setup summary when nothing is selected.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدّد شيئًا بعد'**
  String get importNothing;

  /// Setup summary of what is selected.
  ///
  /// In ar, this message translates to:
  /// **'محدّد: {parts}'**
  String importSelected(String parts);

  /// A number of ajza (juz).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{جزء واحد} =2{جزءان} few{{n} أجزاء} many{{n} جزءًا} other{{n} جزء}}'**
  String juzCount(int count, String n);

  /// A number of surahs.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سورة واحدة} =2{سورتان} few{{n} سور} many{{n} سورة} other{{n} سورة}}'**
  String surahCount(int count, String n);

  /// A number of ranges.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مقطع واحد} =2{مقطعان} few{{n} مقاطع} many{{n} مقطعًا} other{{n} مقطع}}'**
  String rangeCount(int count, String n);

  /// Accessibility label of a juz cell.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}'**
  String juzCell(String n);

  /// Accessibility label of a surah cell.
  ///
  /// In ar, this message translates to:
  /// **'السورة {n}، {name}'**
  String surahCell(String n, String name);

  /// Remove a custom range.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get removeRange;

  /// Setup step: new memorization.
  ///
  /// In ar, this message translates to:
  /// **'هل تحفظ جديدًا؟'**
  String get newTitle;

  /// Setup: new memorization explanation.
  ///
  /// In ar, this message translates to:
  /// **'نقترح عليك كل يوم مقدارًا تحفظه، وتؤكّد أنت ما حفظته فعلًا.'**
  String get newSubtitle;

  /// Setup: memorize new material.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get newYes;

  /// Setup: yes hint.
  ///
  /// In ar, this message translates to:
  /// **'أحفظ مقدارًا كل يوم'**
  String get newYesHint;

  /// Setup: revision only.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get newNo;

  /// Setup: no hint.
  ///
  /// In ar, this message translates to:
  /// **'أراجع ما أحفظه فقط'**
  String get newNoHint;

  /// Daily amount unit.
  ///
  /// In ar, this message translates to:
  /// **'آيات'**
  String get newUnitAyahs;

  /// Daily amount unit.
  ///
  /// In ar, this message translates to:
  /// **'صفحات'**
  String get newUnitPages;

  /// Daily amount stepper label.
  ///
  /// In ar, this message translates to:
  /// **'المقدار اليومي'**
  String get newAmount;

  /// Label before the first suggested range.
  ///
  /// In ar, this message translates to:
  /// **'أول ورد'**
  String get newStart;

  /// Button to change where new memorization starts.
  ///
  /// In ar, this message translates to:
  /// **'تغيير البداية'**
  String get newChangeStart;

  /// Start point sheet title.
  ///
  /// In ar, this message translates to:
  /// **'من أين تبدأ؟'**
  String get newStartTitle;

  /// Setup step: revision preset.
  ///
  /// In ar, this message translates to:
  /// **'كيف تحب أن تراجع؟'**
  String get presetTitle;

  /// Setup: preset explanation.
  ///
  /// In ar, this message translates to:
  /// **'اختر نقطة بداية. كل شيء قابل للتعديل لاحقًا من «الخطة».'**
  String get presetSubtitle;

  /// Preset name.
  ///
  /// In ar, this message translates to:
  /// **'للمبتدئ'**
  String get presetStarter;

  /// Starter preset description. Numbers are formatted.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة آخر {near} أيام حفظ يوميًا، والجمعة لمراجعة آخر {week} أيام، والباقي كل {cycle} يومًا.'**
  String presetStarterDesc(String near, String week, String cycle);

  /// Preset name (new, near, far).
  ///
  /// In ar, this message translates to:
  /// **'جديد، قريب، بعيد'**
  String get presetSsm;

  /// Sabaq/sabqi/manzil preset description. Numbers are formatted.
  ///
  /// In ar, this message translates to:
  /// **'صفحة جديدة يوميًا، ومراجعة آخر {pages} صفحة، و{amount} صفحة يوميًا من القديم.'**
  String presetSsmDesc(String pages, String amount);

  /// Preset name.
  ///
  /// In ar, this message translates to:
  /// **'ختمة أسبوعية'**
  String get presetWeekly;

  /// Weekly khatm description. Number is formatted.
  ///
  /// In ar, this message translates to:
  /// **'للحافظ: مراجعة كل المحفوظ في {days} أيام.'**
  String presetWeeklyDesc(String days);

  /// Preset name.
  ///
  /// In ar, this message translates to:
  /// **'ختمة شهرية'**
  String get presetMonthly;

  /// Monthly khatm description. Number is formatted.
  ///
  /// In ar, this message translates to:
  /// **'للحافظ: مراجعة كل المحفوظ في {days} يومًا، جزء يوميًا تقريبًا.'**
  String presetMonthlyDesc(String days);

  /// Preset name.
  ///
  /// In ar, this message translates to:
  /// **'مخصّص'**
  String get presetCustom;

  /// Custom preset description.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من الصفر وابنِ قواعدك بنفسك.'**
  String get presetCustomDesc;

  /// Preset preview header.
  ///
  /// In ar, this message translates to:
  /// **'يوم نموذجي'**
  String get presetTypicalDay;

  /// Custom preset preview.
  ///
  /// In ar, this message translates to:
  /// **'بحسب قواعدك'**
  String get presetPreviewCustom;

  /// Preset preview with no tasks.
  ///
  /// In ar, this message translates to:
  /// **'لا مهام بعد. حدّد ما تحفظه أو فعّل الحفظ الجديد.'**
  String get presetPreviewEmpty;

  /// Very short track label in previews.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get trackShortNew;

  /// Very short track label in previews.
  ///
  /// In ar, this message translates to:
  /// **'قريبة'**
  String get trackShortNear;

  /// Very short track label in previews.
  ///
  /// In ar, this message translates to:
  /// **'بعيدة'**
  String get trackShortFar;

  /// Setup step: rest days.
  ///
  /// In ar, this message translates to:
  /// **'أيام الراحة'**
  String get restTitle;

  /// Setup: rest days explanation.
  ///
  /// In ar, this message translates to:
  /// **'في أيام الراحة لا حفظ ولا مراجعة. يمكنك إضافة المزيد لاحقًا من «الخطة».'**
  String get restSubtitle;

  /// Setup step: notification.
  ///
  /// In ar, this message translates to:
  /// **'التذكير اليومي'**
  String get notifyTitle;

  /// Setup: notification explanation.
  ///
  /// In ar, this message translates to:
  /// **'تذكير واحد في اليوم بالوقت الذي تختاره، ولا تذكير في أيام الراحة أو بعد إتمام الورد.'**
  String get notifySubtitle;

  /// Notification switch.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني كل يوم'**
  String get notifyEnabled;

  /// Notification time label.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get notifyTime;

  /// Name of the Arabic language, always in Arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Name of the English language, always in English.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Map state: nothing memorized.
  ///
  /// In ar, this message translates to:
  /// **'لم يبدأ'**
  String get stateNotStarted;

  /// Map state: some ayahs memorized.
  ///
  /// In ar, this message translates to:
  /// **'جزئي'**
  String get statePartial;

  /// Map state: memorized recently, still in near revision.
  ///
  /// In ar, this message translates to:
  /// **'قيد التثبيت'**
  String get stateConsolidating;

  /// Map state: settled and revised on time.
  ///
  /// In ar, this message translates to:
  /// **'راسخ'**
  String get stateEstablished;

  /// Map state: not revised for longer than its cycle.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get stateDue;

  /// Map view segment: by surah.
  ///
  /// In ar, this message translates to:
  /// **'سورة'**
  String get mapBySurah;

  /// Map view segment: by juz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get mapByJuz;

  /// Map view segment: by hizb.
  ///
  /// In ar, this message translates to:
  /// **'حزب'**
  String get mapByHizb;

  /// A surah by name; the name stays in Arabic.
  ///
  /// In ar, this message translates to:
  /// **'سورة {name}'**
  String surahUnit(String name);

  /// A hizb by number (formatted).
  ///
  /// In ar, this message translates to:
  /// **'الحزب {n}'**
  String hizbCell(String n);

  /// Accessible label of a map cell: unit name and its state.
  ///
  /// In ar, this message translates to:
  /// **'{name}، {state}'**
  String mapCellLabel(String name, String state);

  /// Accessible label of a map legend item: tapping it highlights only the cells in that state (tapping again shows all).
  ///
  /// In ar, this message translates to:
  /// **'إظهار «{state}» فقط'**
  String mapShowOnly(String state);

  /// Progress tile under the memorized juz amount; percent is formatted.
  ///
  /// In ar, this message translates to:
  /// **'جزء محفوظ ({percent}٪)'**
  String summaryJuz(String percent);

  /// Progress tile: pages still in near revision.
  ///
  /// In ar, this message translates to:
  /// **'صفحات قيد التثبيت'**
  String get summaryConsolidating;

  /// Progress tile: pages due for revision.
  ///
  /// In ar, this message translates to:
  /// **'صفحات تحتاج مراجعة'**
  String get summaryDue;

  /// Link from the map to the stats page.
  ///
  /// In ar, this message translates to:
  /// **'الإحصاءات التفصيلية'**
  String get statsDetailed;

  /// Unit sheet: the memorized part of a partial unit.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ منها'**
  String get unitMemorizedPart;

  /// Unit sheet label: when it was memorized.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ'**
  String get unitMemorizedOn;

  /// Unit sheet label: last revision date.
  ///
  /// In ar, this message translates to:
  /// **'آخر مراجعة'**
  String get unitLastRevised;

  /// Unit sheet label: next day with a task on the unit.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة التالية'**
  String get unitNextPlanned;

  /// Unit sheet: no date to show.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء بعد'**
  String get unitNotYet;

  /// Unit sheet: no task on the unit in the projection; days is formatted.
  ///
  /// In ar, this message translates to:
  /// **'ليست في خطة الأيام الـ{days} القادمة'**
  String unitNotPlanned(String days);

  /// Relative day: today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get relToday;

  /// Relative day: yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get relYesterday;

  /// Relative day: tomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get relTomorrow;

  /// Relative day in the past; n is formatted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =2{قبل يومين} few{قبل {n} أيام} other{قبل {n} يومًا}}'**
  String relDaysAgo(int count, String n);

  /// Relative day in the future; n is formatted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =2{بعد يومين} few{بعد {n} أيام} other{بعد {n} يومًا}}'**
  String relInDays(int count, String n);

  /// A date followed by a relative day.
  ///
  /// In ar, this message translates to:
  /// **'{date} ({relative})'**
  String dateWithRelative(String date, String relative);

  /// Unit sheet action: record a revision today.
  ///
  /// In ar, this message translates to:
  /// **'روجعت اليوم'**
  String get unitMarkRevised;

  /// Unit sheet action: mark the unit as known.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمحفوظ'**
  String get unitMarkMemorized;

  /// Unit sheet action: mark the unit as not memorized.
  ///
  /// In ar, this message translates to:
  /// **'ليست محفوظة'**
  String get unitMarkNotMemorized;

  /// Progress tab note while nothing is memorized.
  ///
  /// In ar, this message translates to:
  /// **'حدّد ما تحفظه لتظهر خريطتك هنا.'**
  String get progressEmpty;

  /// Button of the Progress empty note; opens the juz/surah picker.
  ///
  /// In ar, this message translates to:
  /// **'تحديد المحفوظ'**
  String get progressEmptyAction;

  /// Today note when the system dropped the scheduled reminders (e.g. battery management).
  ///
  /// In ar, this message translates to:
  /// **'قد يكون هاتفك يوقف تذكيرات راسخ.'**
  String get reminderWipedNote;

  /// Opens the reminder help sheet from the Today note.
  ///
  /// In ar, this message translates to:
  /// **'ماذا أفعل؟'**
  String get reminderWipedAction;

  /// Snack bar after recording a revision from the map.
  ///
  /// In ar, this message translates to:
  /// **'سُجّلت المراجعة.'**
  String get unitRevisedDone;

  /// Snack bar after marking a unit as memorized.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف إلى المحفوظ.'**
  String get unitMemorizedDone;

  /// Snack bar after marking a unit as not memorized.
  ///
  /// In ar, this message translates to:
  /// **'أُزيل من المحفوظ.'**
  String get unitUnmarkedDone;

  /// Unit sheet action on established («راسخ») material: mark it as needing revision.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get unitMarkNeedsRevision;

  /// Snack bar after marking a unit as needing revision.
  ///
  /// In ar, this message translates to:
  /// **'عُلِّم أنه يحتاج مراجعة.'**
  String get unitNeedsRevisionDone;

  /// Unit sheet: question before marking a unit as memorized.
  ///
  /// In ar, this message translates to:
  /// **'كيف تحفظه؟'**
  String get unitHowKnownTitle;

  /// Unit sheet choice: memorized now (default).
  ///
  /// In ar, this message translates to:
  /// **'حفظته الآن'**
  String get unitKnownNew;

  /// Unit sheet choice hint: memorized now.
  ///
  /// In ar, this message translates to:
  /// **'يبقى في المراجعة القريبة حتى يثبت.'**
  String get unitKnownNewHint;

  /// Unit sheet choice: known well (the established state's name).
  ///
  /// In ar, this message translates to:
  /// **'راسخ'**
  String get unitKnownSolid;

  /// Unit sheet choice hint: known well.
  ///
  /// In ar, this message translates to:
  /// **'تحفظه جيدًا، فيدخل المراجعة البعيدة.'**
  String get unitKnownSolidHint;

  /// Unit sheet choice: known but needing revision.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get unitKnownWeak;

  /// Unit sheet choice hint: known but needing revision.
  ///
  /// In ar, this message translates to:
  /// **'تحفظه لكنه يحتاج مراجعة، فيظهر كذلك حتى تراجعه.'**
  String get unitKnownWeakHint;

  /// Stats page title.
  ///
  /// In ar, this message translates to:
  /// **'الإحصاءات'**
  String get statsTitle;

  /// Stats section: totals.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ'**
  String get statsTotalTitle;

  /// Stats section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل ما حفظته أو حدّدته كمحفوظ.'**
  String get statsTotalSubtitle;

  /// Stats tile label under an ayah count.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آية} =2{آيتان} few{آيات} other{آية}}'**
  String statsAyahs(int count);

  /// Stats tile label under a page count.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{صفحة} =2{صفحتان} few{صفحات} other{صفحة}}'**
  String statsPages(num count);

  /// Stats tile label under the memorized percentage.
  ///
  /// In ar, this message translates to:
  /// **'من المصحف'**
  String get statsShare;

  /// Stats tile label under the juz equivalent.
  ///
  /// In ar, this message translates to:
  /// **'جزء تقريبًا'**
  String get statsJuz;

  /// A percentage; value is formatted.
  ///
  /// In ar, this message translates to:
  /// **'{value}٪'**
  String percent(String value);

  /// Stats section: activity.
  ///
  /// In ar, this message translates to:
  /// **'النشاط في الأسابيع الأخيرة'**
  String get statsActivityTitle;

  /// Stats section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات التي حفظتها وراجعتها كل أسبوع.'**
  String get statsActivitySubtitle;

  /// Stats: amount this week (formatted page count).
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع: {pages}'**
  String statsThisWeek(String pages);

  /// Stats: nothing this week.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء مسجّل هذا الأسبوع بعد.'**
  String get statsThisWeekNone;

  /// Accessible label of a week bar.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع {date}: حفظ {memorized}، مراجعة {revised}'**
  String statsWeekLabel(String date, String memorized, String revised);

  /// Activity legend: revision.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get statsRevision;

  /// Stats section: state distribution.
  ///
  /// In ar, this message translates to:
  /// **'حال المحفوظ'**
  String get statsStatesTitle;

  /// Stats section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'بالصفحات، من المصحف كله.'**
  String get statsStatesSubtitle;

  /// Info tip explaining the states.
  ///
  /// In ar, this message translates to:
  /// **'«قيد التثبيت»: حُفظ حديثًا وما زال في المراجعة القريبة. «راسخ»: ثبت ويُراجع في موعده. «يحتاج مراجعة»: مرّت عليه مدة أطول من دورته، أو علّمته كذلك.'**
  String get statsStatesInfo;

  /// Stats section: estimated completion date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ المتوقع للختم'**
  String get statsEstimateTitle;

  /// Info tip for the estimate.
  ///
  /// In ar, this message translates to:
  /// **'تقدير تقريبي بحسب مقدار الحفظ اليومي في خطتك، دون أيام الراحة. ليس موعدًا ملزمًا.'**
  String get statsEstimateInfo;

  /// Estimated completion sentence.
  ///
  /// In ar, this message translates to:
  /// **'بالمقدار الحالي تختم حفظ المصحف نحو {date}.'**
  String statsEstimateDate(String date);

  /// Estimate unavailable: new memorization is off.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الحفظ الجديد في الخطة لترى تقديرًا.'**
  String get statsEstimateOff;

  /// Estimate when everything is memorized.
  ///
  /// In ar, this message translates to:
  /// **'حفظت المصحف كله. بارك الله فيك.'**
  String get statsEstimateDone;

  /// Estimate too far away.
  ///
  /// In ar, this message translates to:
  /// **'المقدار الحالي صغير جدًا لتقدير قريب.'**
  String get statsEstimateFar;

  /// Stats estimate card when the estimate is turned off.
  ///
  /// In ar, this message translates to:
  /// **'مخفي حاليًا. يعطيك تاريخًا تقريبيًا لختم حفظ المصحف بحسب خطتك.'**
  String get statsEstimateHidden;

  /// Button on the stats estimate card that turns the estimate on.
  ///
  /// In ar, this message translates to:
  /// **'إظهار التقدير'**
  String get statsEstimateShow;

  /// Title of the dialog confirming the estimate is turned on.
  ///
  /// In ar, this message translates to:
  /// **'إظهار التاريخ المتوقع؟'**
  String get statsEstimateConfirmTitle;

  /// Body of the dialog confirming the estimate is turned on. more is the More tab name, section the settings section holding the switch.
  ///
  /// In ar, this message translates to:
  /// **'هذا التاريخ تقدير فقط بحسب مقدار الحفظ اليومي في خطتك الحالية، ويتغيّر إذا تغيّرت الخطة أو سير حفظك. ليس موعدًا ملزمًا.\n\nيمكنك إخفاؤه متى شئت من «{more}» ضمن «{section}».'**
  String statsEstimateConfirmBody(String more, String section);

  /// Confirm button of the estimate dialog.
  ///
  /// In ar, this message translates to:
  /// **'إظهار'**
  String get statsEstimateConfirmAction;

  /// Joins items of a short list (not the last), e.g. weekdays.
  ///
  /// In ar, this message translates to:
  /// **' و'**
  String get listAndSeparator;

  /// Joins the last item of a short list.
  ///
  /// In ar, this message translates to:
  /// **' و'**
  String get listAndLast;

  /// Joins clauses of a summary sentence.
  ///
  /// In ar, this message translates to:
  /// **'، و'**
  String get clauseJoin;

  /// Cadence: every day.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get cadenceDaily;

  /// Cadence or rest on weekdays; days is a joined list of weekday names (indefinite).
  ///
  /// In ar, this message translates to:
  /// **'كل {days}'**
  String everyWeekdays(String days);

  /// Weekday name after «كل» (ISO number).
  ///
  /// In ar, this message translates to:
  /// **'{day, select, 1{اثنين} 2{ثلاثاء} 3{أربعاء} 4{خميس} 5{جمعة} 6{سبت} 7{أحد} other{}}'**
  String weekdayIndefinite(String day);

  /// Cadence on days of the month; days are formatted.
  ///
  /// In ar, this message translates to:
  /// **'يوم {days} من كل شهر {calendar}'**
  String monthDaysPhrase(String days, String calendar);

  /// Adjective for a Hijri month.
  ///
  /// In ar, this message translates to:
  /// **'هجري'**
  String get calendarHijri;

  /// Adjective for a Gregorian month.
  ///
  /// In ar, this message translates to:
  /// **'ميلادي'**
  String get calendarGregorian;

  /// Rotation pool: established material.
  ///
  /// In ar, this message translates to:
  /// **'كل المحفوظ الراسخ'**
  String get poolEstablished;

  /// Rotation pool: all memorized.
  ///
  /// In ar, this message translates to:
  /// **'كل ما حفظته'**
  String get poolAllMemorized;

  /// Rotation pool as an object in a sentence.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ الراسخ'**
  String get poolEstablishedObject;

  /// Rotation pool as an object in a sentence.
  ///
  /// In ar, this message translates to:
  /// **'كل ما حفظته'**
  String get poolAllObject;

  /// Rotation sizing: cycle length; n is formatted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دورة كل يوم} =2{دورة كل يومين} few{دورة كل {n} أيام} other{دورة كل {n} يومًا}}'**
  String sizingCycle(int count, String n);

  /// Rotation sizing: daily amount (formatted pages).
  ///
  /// In ar, this message translates to:
  /// **'{pages} في كل يوم مراجعة'**
  String sizingAmount(String pages);

  /// Rule row subtitle of a near rule.
  ///
  /// In ar, this message translates to:
  /// **'{cadence}، مراجعة قريبة'**
  String ruleNearSubtitle(String cadence);

  /// Two parts of a phrase.
  ///
  /// In ar, this message translates to:
  /// **'{first}، {second}'**
  String twoParts(String first, String second);

  /// Summary clause for a near rule by days; phrase like «آخر ٣ أيام حفظ».
  ///
  /// In ar, this message translates to:
  /// **'راجع ما حفظته في {phrase}'**
  String summaryReviseDays(String phrase);

  /// Summary clause for a near rule by pages; phrase like «آخر ٢٠ صفحة».
  ///
  /// In ar, this message translates to:
  /// **'راجع {phrase} حفظتها'**
  String summaryRevisePages(String phrase);

  /// Summary clause: new memorization amount.
  ///
  /// In ar, this message translates to:
  /// **'احفظ نحو {amount}'**
  String summaryMemorize(String amount);

  /// Bold label at the start of a summary line.
  ///
  /// In ar, this message translates to:
  /// **'{text}:'**
  String summaryLabel(String text);

  /// Ends a sentence.
  ///
  /// In ar, this message translates to:
  /// **'{text}.'**
  String sentence(String text);

  /// Summary label of an established-material rotation.
  ///
  /// In ar, this message translates to:
  /// **'الباقي'**
  String get summaryPoolEstablished;

  /// Summary label of an all-memorized rotation.
  ///
  /// In ar, this message translates to:
  /// **'كل المحفوظ'**
  String get summaryPoolAll;

  /// Summary: rotation cycle; n is formatted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{كل يوم} =2{مرة كل يومين} few{مرة كل {n} أيام} other{مرة كل {n} يومًا}}'**
  String summaryCycle(int count, String n);

  /// Summary: rotation daily amount.
  ///
  /// In ar, this message translates to:
  /// **'{pages} في كل يوم مراجعة'**
  String summaryAmount(String pages);

  /// Summary: computed daily amount of a rotation.
  ///
  /// In ar, this message translates to:
  /// **'نحو {pages} يوميًا'**
  String summaryAbout(String pages);

  /// Summary: weekly rest.
  ///
  /// In ar, this message translates to:
  /// **'راحة'**
  String get summaryRest;

  /// Summary: weekly rest from new memorization only.
  ///
  /// In ar, this message translates to:
  /// **'بلا حفظ جديد'**
  String get summaryRestNewOnly;

  /// Summary of an empty plan.
  ///
  /// In ar, this message translates to:
  /// **'لا قواعد بعد. فعّل الحفظ الجديد أو أضف قاعدة مراجعة.'**
  String get summaryEmpty;

  /// A span of two dates.
  ///
  /// In ar, this message translates to:
  /// **'{from} إلى {to}'**
  String dateSpan(String from, String to);

  /// Days of a Hijri month every year.
  ///
  /// In ar, this message translates to:
  /// **'{from} إلى {to} {month}'**
  String hijriDaySpan(String from, String to, String month);

  /// Rest-day repeat: weekly.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعي'**
  String get restWeekly;

  /// Rest-day repeat: one-off.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة'**
  String get restOnce;

  /// Rest-day repeat: monthly.
  ///
  /// In ar, this message translates to:
  /// **'كل شهر'**
  String get restMonthly;

  /// Rest-day repeat: yearly.
  ///
  /// In ar, this message translates to:
  /// **'كل سنة'**
  String get restYearly;

  /// Missed-day policy: shift.
  ///
  /// In ar, this message translates to:
  /// **'أزِح الجدول'**
  String get missedShift;

  /// Missed-day policy hint.
  ///
  /// In ar, this message translates to:
  /// **'تكمل من حيث توقفت، وتنتهي الدورة لاحقًا قليلًا.'**
  String get missedShiftHint;

  /// Missed-day policy: spread.
  ///
  /// In ar, this message translates to:
  /// **'وزّع على بقية الدورة'**
  String get missedSpread;

  /// Missed-day policy hint.
  ///
  /// In ar, this message translates to:
  /// **'يزيد مقدار الأيام القادمة قليلًا لتنتهي في موعدها.'**
  String get missedSpreadHint;

  /// Missed-day policy: skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ'**
  String get missedSkip;

  /// Missed-day policy hint.
  ///
  /// In ar, this message translates to:
  /// **'يُترك الجزء الفائت لهذه الدورة، وتمضي.'**
  String get missedSkipHint;

  /// Boundary: no snapping.
  ///
  /// In ar, this message translates to:
  /// **'المقدار تمامًا'**
  String get boundaryAyah;

  /// Boundary hint.
  ///
  /// In ar, this message translates to:
  /// **'بلا تقريب، وقد ينتهي الورد وسط صفحة.'**
  String get boundaryAyahHint;

  /// Boundary: page.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الصفحة'**
  String get boundaryPage;

  /// Boundary hint.
  ///
  /// In ar, this message translates to:
  /// **'أقرب نهاية صفحة.'**
  String get boundaryPageHint;

  /// Boundary: rub.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الربع'**
  String get boundaryRub;

  /// Boundary hint.
  ///
  /// In ar, this message translates to:
  /// **'أقرب نهاية ربع حزب.'**
  String get boundaryRubHint;

  /// Boundary: hizb.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الحزب'**
  String get boundaryHizb;

  /// Boundary hint.
  ///
  /// In ar, this message translates to:
  /// **'أقرب نهاية حزب، فيتفاوت المقدار أكثر.'**
  String get boundaryHizbHint;

  /// Boundary: surah.
  ///
  /// In ar, this message translates to:
  /// **'نهاية السورة'**
  String get boundarySurah;

  /// Boundary hint.
  ///
  /// In ar, this message translates to:
  /// **'أقرب نهاية سورة، والسور الطويلة تُقسم عند نهاية صفحة.'**
  String get boundarySurahHint;

  /// Accessible label of an empty preview day.
  ///
  /// In ar, this message translates to:
  /// **'{date}: لا مهام'**
  String previewDayEmpty(String date);

  /// Accessible label of a preview day.
  ///
  /// In ar, this message translates to:
  /// **'{date}: {parts}'**
  String previewDay(String date, String parts);

  /// Closes a sheet after changes.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// Plan section title.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ الجديد'**
  String get planNewTitle;

  /// Plan section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'مقدار تقريبي نقترحه كل يوم. تسجّل بعدها ما حفظته فعلًا.'**
  String get planNewSubtitle;

  /// Switch in the new memorization sheet.
  ///
  /// In ar, this message translates to:
  /// **'اقترح حفظًا جديدًا كل يوم'**
  String get planNewEnabled;

  /// Plan row.
  ///
  /// In ar, this message translates to:
  /// **'المقدار اليومي المقترح'**
  String get planNewAmount;

  /// Plan row value when new memorization is off.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get planNewOff;

  /// Plan section title.
  ///
  /// In ar, this message translates to:
  /// **'حدود المقاطع'**
  String get planBoundaryTitle;

  /// Plan section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'أين ينتهي ورد المراجعة البعيدة كل يوم.'**
  String get planBoundarySubtitle;

  /// Plan row.
  ///
  /// In ar, this message translates to:
  /// **'أنهِ المقطع عند'**
  String get planBoundaryRow;

  /// Preset change confirmation title.
  ///
  /// In ar, this message translates to:
  /// **'التبديل إلى «{name}»؟'**
  String presetConfirmTitle(String name);

  /// Preset change confirmation body.
  ///
  /// In ar, this message translates to:
  /// **'تُستبدل قواعد المراجعة ومقدار الحفظ بما في القالب. أيام الراحة تبقى، وسجلّك لا يتغير. ترى المعاينة قبل الحفظ.'**
  String get presetConfirmBody;

  /// Preset change confirmation button.
  ///
  /// In ar, this message translates to:
  /// **'استبدال'**
  String get presetConfirmAction;

  /// Preset sheet subtitle in Plan.
  ///
  /// In ar, this message translates to:
  /// **'اختر قالبًا لتبدأ منه من جديد.'**
  String get presetSheetSubtitle;

  /// Rest weekday sheet title.
  ///
  /// In ar, this message translates to:
  /// **'أيام الراحة الأسبوعية'**
  String get planRestAddTitle;

  /// Rest weekday sheet subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر أيامًا تتكرر كل أسبوع.'**
  String get planRestAddSubtitle;

  /// Adds a revision rule.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قاعدة'**
  String get ruleAdd;

  /// Rest scope: pause everything.
  ///
  /// In ar, this message translates to:
  /// **'كل شيء'**
  String get restScopeAll;

  /// Rest scope: pause new memorization only.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ فقط'**
  String get restScopeNewOnly;

  /// Tooltip of the remove button.
  ///
  /// In ar, this message translates to:
  /// **'إزالة يوم الراحة'**
  String get restRemove;

  /// Adds a one-off rest day (a single date).
  ///
  /// In ar, this message translates to:
  /// **'إضافة يوم راحة'**
  String get restAdd;

  /// Opens the weekly rest weekday picker.
  ///
  /// In ar, this message translates to:
  /// **'إضافة راحة أسبوعية'**
  String get restAddWeekly;

  /// One-off rest day sheet title.
  ///
  /// In ar, this message translates to:
  /// **'يوم راحة'**
  String get planRestDateTitle;

  /// One-off rest day sheet subtitle.
  ///
  /// In ar, this message translates to:
  /// **'ليوم واحد لا يتكرر.'**
  String get planRestDateSubtitle;

  /// Label of the date row in the one-off rest day sheet.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get planRestDateLabel;

  /// Label above the scope choice in the one-off rest day sheet.
  ///
  /// In ar, this message translates to:
  /// **'ما يتوقف في هذا اليوم'**
  String get planRestDateScope;

  /// Confirms the one-off rest day.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get planRestDateAdd;

  /// Plan header subtitle with the plan name.
  ///
  /// In ar, this message translates to:
  /// **'مبنية على «{name}»'**
  String planBasedOn(String name);

  /// Plan section title above the plain-language summary of the plan.
  ///
  /// In ar, this message translates to:
  /// **'خطتك باختصار'**
  String get planSummaryTitle;

  /// Opens the preset picker.
  ///
  /// In ar, this message translates to:
  /// **'القوالب'**
  String get planPresets;

  /// Plan section title.
  ///
  /// In ar, this message translates to:
  /// **'قواعد المراجعة'**
  String get planRulesTitle;

  /// Plan section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل قاعدة تحدد ماذا تراجع، ومتى، وكم.'**
  String get planRulesSubtitle;

  /// Info tip on rules.
  ///
  /// In ar, this message translates to:
  /// **'القريبة لما حفظته حديثًا حتى يثبت. والبعيدة تدور على ما ثبت، فتمر عليه كله في المدة التي تختارها. ينتقل المحفوظ من القريبة إلى البعيدة تلقائيًا.'**
  String get planRulesInfo;

  /// Plan section title; days is formatted (14).
  ///
  /// In ar, this message translates to:
  /// **'معاينة {days} يومًا'**
  String planPreviewTitle(String days);

  /// Plan section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'حجم الورد المتوقع لكل يوم بحسب قواعدك. الأيام الفارغة أيام راحة أو بلا مهام.'**
  String get planPreviewSubtitle;

  /// Plan section title.
  ///
  /// In ar, this message translates to:
  /// **'إذا فاتتك مراجعة'**
  String get planMissedTitle;

  /// Plan section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'للمراجعة البعيدة فقط. الحفظ الجديد يكمل دائمًا من حيث توقفت.'**
  String get planMissedSubtitle;

  /// Info tip on the missed-day policy.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة القريبة تتبع آخر ما حفظته، فلا يتراكم منها شيء. وما فاتك منها يبقى «قيد التثبيت» في الخريطة حتى تراجعه.'**
  String get planMissedInfo;

  /// Plan section subtitle.
  ///
  /// In ar, this message translates to:
  /// **'لكل يوم راحة أن يوقف كل شيء، أو الحفظ الجديد فقط.'**
  String get planRestSubtitle;

  /// Save bar note.
  ///
  /// In ar, this message translates to:
  /// **'تغييرات غير محفوظة. تسري من اليوم، وسجلّك السابق لا يتغير.'**
  String get planUnsaved;

  /// Snack bar after saving the plan.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الخطة.'**
  String get planSaved;

  /// Save bar button.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get planSave;

  /// Save bar button.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get planDiscard;

  /// No-plan action: pick a preset.
  ///
  /// In ar, this message translates to:
  /// **'اختر قالبًا'**
  String get planPickPreset;

  /// Rule editor title for a new rule.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة جديدة'**
  String get ruleNewTitle;

  /// Rule editor title.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة مراجعة'**
  String get ruleEditTitle;

  /// Rule editor step 1.
  ///
  /// In ar, this message translates to:
  /// **'أولًا: ماذا تراجع؟'**
  String get ruleStepWhat;

  /// Info tip on selectors.
  ///
  /// In ar, this message translates to:
  /// **'«أيام حفظت فيها» تتجاهل أيام الراحة والانقطاع، فتبقى المراجعة على آخر ما حفظته مهما طال الغياب. «أيام من التقويم» تعدّ كل يوم، فإن غبت أسبوعًا لم يبقَ فيها شيء.'**
  String get ruleStepWhatInfo;

  /// Rule editor step 2.
  ///
  /// In ar, this message translates to:
  /// **'ثانيًا: متى؟'**
  String get ruleStepWhen;

  /// Rule editor step 3.
  ///
  /// In ar, this message translates to:
  /// **'ثالثًا: كم؟'**
  String get ruleStepHowMuch;

  /// Info tip on sizing.
  ///
  /// In ar, this message translates to:
  /// **'«مدة الدورة»: تحدد عدد الأيام ونحسب المقدار اليومي. «مقدار يومي»: تحدد الصفحات ونحسب طول الدورة.'**
  String get ruleStepHowMuchInfo;

  /// Rule editor footer when invalid.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الاختيار لحفظ القاعدة.'**
  String get ruleIncomplete;

  /// Rule editor button.
  ///
  /// In ar, this message translates to:
  /// **'حفظ القاعدة'**
  String get ruleSave;

  /// Rule editor delete button.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get ruleDelete;

  /// Rule editor summary of a rotation rule.
  ///
  /// In ar, this message translates to:
  /// **'راجع {pool} بالتناوب، {sizing}'**
  String ruleRotationSentence(String pool, String sizing);

  /// Rule editor hint with an empty pool.
  ///
  /// In ar, this message translates to:
  /// **'لا محفوظ في هذه المجموعة بعد، فلا مهام لها حتى تحفظ أو تحدد ما تحفظه.'**
  String get ruleSizingEmpty;

  /// Rule editor computed daily amount.
  ///
  /// In ar, this message translates to:
  /// **'نحو {perDay} في كل يوم مراجعة، من {pool} في المجموعة.'**
  String ruleSizingPerDay(String perDay, String pool);

  /// Rule editor computed cycle length; n is formatted.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دورة كاملة كل يوم، من {pool} في المجموعة.} =2{نحو دورة كاملة كل يومين، من {pool} في المجموعة.} few{نحو دورة كاملة كل {n} أيام، من {pool} في المجموعة.} other{نحو دورة كاملة كل {n} يومًا، من {pool} في المجموعة.}}'**
  String ruleSizingCycle(int count, String pool, String n);

  /// Sizing segment.
  ///
  /// In ar, this message translates to:
  /// **'مدة الدورة'**
  String get ruleSizingByCycle;

  /// Sizing segment.
  ///
  /// In ar, this message translates to:
  /// **'مقدار يومي'**
  String get ruleSizingByAmount;

  /// Stepper label.
  ///
  /// In ar, this message translates to:
  /// **'أيام الدورة'**
  String get ruleCycleDays;

  /// Stepper label.
  ///
  /// In ar, this message translates to:
  /// **'صفحات يوميًا'**
  String get rulePagesPerDay;

  /// Selector option.
  ///
  /// In ar, this message translates to:
  /// **'آخر … أيام حفظت فيها'**
  String get selMemDays;

  /// Selector hint.
  ///
  /// In ar, this message translates to:
  /// **'تُعدّ أيام الحفظ فقط. أيام الراحة والانقطاع لا تُحسب.'**
  String get selMemDaysHint;

  /// Selector option.
  ///
  /// In ar, this message translates to:
  /// **'آخر … أيام من التقويم'**
  String get selCalDays;

  /// Selector hint.
  ///
  /// In ar, this message translates to:
  /// **'تُعدّ كل الأيام، حفظت فيها أم لم تحفظ.'**
  String get selCalDaysHint;

  /// Selector option.
  ///
  /// In ar, this message translates to:
  /// **'آخر … صفحات حفظتها'**
  String get selLastPages;

  /// Selector hint.
  ///
  /// In ar, this message translates to:
  /// **'بالمقدار لا بالأيام.'**
  String get selLastPagesHint;

  /// Selector hint.
  ///
  /// In ar, this message translates to:
  /// **'ما تجاوز المراجعة القريبة وثبت.'**
  String get selEstablishedHint;

  /// Selector hint.
  ///
  /// In ar, this message translates to:
  /// **'القديم والجديد معًا.'**
  String get selAllHint;

  /// Selector option.
  ///
  /// In ar, this message translates to:
  /// **'مقطع محدد'**
  String get selFixedRange;

  /// Selector hint.
  ///
  /// In ar, this message translates to:
  /// **'سور أو أجزاء تختارها.'**
  String get selFixedRangeHint;

  /// Adds a range to a fixed-range rule.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مقطع'**
  String get selFixedRangeAdd;

  /// Stepper label for N.
  ///
  /// In ar, this message translates to:
  /// **'العدد'**
  String get selCount;

  /// Cadence segment.
  ///
  /// In ar, this message translates to:
  /// **'أيام الأسبوع'**
  String get cadenceWeekdays;

  /// Cadence segment.
  ///
  /// In ar, this message translates to:
  /// **'أيام الشهر'**
  String get cadenceMonthDays;

  /// Month days row when empty.
  ///
  /// In ar, this message translates to:
  /// **'اختر أيامًا من الشهر'**
  String get cadenceMonthDaysNone;

  /// Month days sheet title.
  ///
  /// In ar, this message translates to:
  /// **'أيام من الشهر'**
  String get cadenceMonthDaysTitle;

  /// Month days sheet subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اليوم الذي لا يحتويه شهر ما لا يُحسب فيه.'**
  String get cadenceMonthDaysSubtitle;

  /// Calendar choice.
  ///
  /// In ar, this message translates to:
  /// **'هجري'**
  String get calendarHijriName;

  /// Calendar choice.
  ///
  /// In ar, this message translates to:
  /// **'ميلادي'**
  String get calendarGregorianName;

  /// Settings section.
  ///
  /// In ar, this message translates to:
  /// **'العرض'**
  String get settingsDisplay;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'الأرقام'**
  String get settingsDigits;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get settingsTheme;

  /// Theme: follow the system.
  ///
  /// In ar, this message translates to:
  /// **'تلقائي'**
  String get themeSystem;

  /// Theme: light.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// Theme: dark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// Settings section.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get settingsDate;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'التقويم'**
  String get settingsCalendar;

  /// Calendar choice: both.
  ///
  /// In ar, this message translates to:
  /// **'كلاهما'**
  String get calendarBoth;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ الأبرز'**
  String get settingsPrimaryCalendar;

  /// Settings row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'يظهر بخط أكبر، والآخر تحته'**
  String get settingsPrimaryCalendarHint;

  /// Calendar as a noun.
  ///
  /// In ar, this message translates to:
  /// **'الهجري'**
  String get calendarHijriDefinite;

  /// Calendar as a noun.
  ///
  /// In ar, this message translates to:
  /// **'الميلادي'**
  String get calendarGregorianDefinite;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'ضبط التاريخ الهجري'**
  String get settingsHijriOffset;

  /// Settings row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'إن اختلف عن رؤية الهلال في بلدك'**
  String get settingsHijriOffsetHint;

  /// Hijri adjustment value; n is the signed formatted number, count its absolute value.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, other{{n} يوم}}'**
  String hijriOffsetValue(int count, String n);

  /// Hijri adjustment sheet subtitle.
  ///
  /// In ar, this message translates to:
  /// **'قدّم التاريخ الهجري أو أخّره حتى يوافق بداية الشهر في بلدك.'**
  String get settingsHijriOffsetSheet;

  /// Stepper label.
  ///
  /// In ar, this message translates to:
  /// **'الأيام'**
  String get hijriOffsetDays;

  /// Preview of today with the adjustment.
  ///
  /// In ar, this message translates to:
  /// **'اليوم: {date}'**
  String hijriOffsetPreview(String date);

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'بداية الأسبوع'**
  String get settingsWeekStart;

  /// Settings section.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ والمراجعة'**
  String get settingsMemorization;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get settingsMushaf;

  /// Settings row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'المصحف الوحيد المتاح حاليًا'**
  String get settingsMushafHint;

  /// Mushaf name with its page count (formatted).
  ///
  /// In ar, this message translates to:
  /// **'المدينة ({pages} صفحة)'**
  String mushafMadani(String pages);

  /// Settings row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'يظهر في الإحصاءات'**
  String get settingsEstimateHint;

  /// Note under the reminder settings.
  ///
  /// In ar, this message translates to:
  /// **'تذكير واحد في اليوم كحد أقصى. لا يصل في أيام الراحة ولا بعد إتمام ورد اليوم.'**
  String get settingsReminderNote;

  /// Settings section.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get dataTitle;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'تصدير إلى ملف JSON'**
  String get exportJson;

  /// Settings row.
  ///
  /// In ar, this message translates to:
  /// **'استيراد من ملف JSON'**
  String get importJson;

  /// Settings row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'يستبدل كل بياناتك الحالية'**
  String get importJsonHint;

  /// Note under data rows.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك على هذا الجهاز، وفي النسخ الاحتياطي لهاتفك إن كنت فعّلته. لا حساب، ولا خوادم.'**
  String get dataNote;

  /// Snack bar after export.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ الملف.'**
  String get exportDone;

  /// Snack bar when export fails.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الملف.'**
  String get exportFailed;

  /// Snack bar when the file cannot be read.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة الملف.'**
  String get importReadFailed;

  /// Snack bar after import.
  ///
  /// In ar, this message translates to:
  /// **'استُوردت البيانات.'**
  String get importDone;

  /// Import error sheet title.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن استيراد هذا الملف'**
  String get importErrorTitle;

  /// Import error: not JSON.
  ///
  /// In ar, this message translates to:
  /// **'الملف ليس بصيغة JSON. اختر ملفًا صدّرته من راسخ.'**
  String get importErrorNotJson;

  /// Import error: not a Rasikh file.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف ليس نسخة من بيانات راسخ.'**
  String get importErrorNotRasikh;

  /// Import error: newer format.
  ///
  /// In ar, this message translates to:
  /// **'صُدّر هذا الملف من إصدار أحدث من راسخ. حدّث التطبيق ثم أعد المحاولة.'**
  String get importErrorVersion;

  /// Import error: invalid content.
  ///
  /// In ar, this message translates to:
  /// **'الملف من راسخ لكن بعض محتواه غير صالح، فلم يُستورد شيء.'**
  String get importErrorInvalid;

  /// Import confirmation title.
  ///
  /// In ar, this message translates to:
  /// **'استبدال كل بياناتك؟'**
  String get importConfirmTitle;

  /// Import confirmation body with formatted counts.
  ///
  /// In ar, this message translates to:
  /// **'نسخة من {date} فيها {events} و{plans}. ستحلّ محل خطتك وسجلّك وإعداداتك الحالية، ولا يمكن التراجع.'**
  String importConfirmBody(String date, String events, String plans);

  /// A number of history entries.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا سجلات} =1{سجل واحد} =2{سجلّان} few{{n} سجلات} many{{n} سجلًا} other{{n} سجل}}'**
  String entryCount(int count, String n);

  /// A number of plans.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا خطط} =1{خطة واحدة} =2{خطتان} few{{n} خطط} many{{n} خطة} other{{n} خطة}}'**
  String planCount(int count, String n);

  /// Import confirmation button.
  ///
  /// In ar, this message translates to:
  /// **'استبدال واستيراد'**
  String get importConfirmAction;

  /// History page title.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get historyTitle;

  /// History filter: all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get historyAll;

  /// History filter: unmarked and not today.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get historyOther;

  /// Empty history.
  ///
  /// In ar, this message translates to:
  /// **'لا سجلات هنا بعد.'**
  String get historyEmpty;

  /// History entry action.
  ///
  /// In ar, this message translates to:
  /// **'تغيير التاريخ'**
  String get entryEditDate;

  /// About page title.
  ///
  /// In ar, this message translates to:
  /// **'عن راسخ'**
  String get aboutTitle;

  /// App version line.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}'**
  String aboutVersion(String version);

  /// About section.
  ///
  /// In ar, this message translates to:
  /// **'الترخيص'**
  String get aboutLicenseTitle;

  /// About row.
  ///
  /// In ar, this message translates to:
  /// **'برنامج حر ومفتوح المصدر'**
  String get aboutLicense;

  /// About row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'رخصة GPL-3.0 أو أحدث. لك أن تستخدمه وتدرسه وتعدّله وتشاركه.'**
  String get aboutLicenseHint;

  /// About row.
  ///
  /// In ar, this message translates to:
  /// **'الشيفرة المصدرية'**
  String get aboutSource;

  /// Tooltip.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرابط'**
  String get aboutCopyLink;

  /// Snack bar.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ الرابط.'**
  String get aboutLinkCopied;

  /// About section.
  ///
  /// In ar, this message translates to:
  /// **'شكر وتقدير'**
  String get aboutCredits;

  /// Credit row.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المصحف'**
  String get aboutCreditQuran;

  /// Credit row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'حدود الصفحات والأجزاء والأحزاب وأسماء السور من مشروع quran_android (رخصة GPL-3.0).'**
  String get aboutCreditQuranHint;

  /// Credit row.
  ///
  /// In ar, this message translates to:
  /// **'الخطوط'**
  String get aboutCreditFonts;

  /// Credit row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'Noto Sans Arabic وNoto Kufi Arabic وAmiri وInter، برخصة SIL Open Font License 1.1.'**
  String get aboutCreditFontsHint;

  /// Credit row.
  ///
  /// In ar, this message translates to:
  /// **'SQLite'**
  String get aboutCreditSqlite;

  /// Credit row subtitle.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة البيانات، وهي ملك عام.'**
  String get aboutCreditSqliteHint;

  /// Opens the license page.
  ///
  /// In ar, this message translates to:
  /// **'تراخيص المكتبات'**
  String get aboutPackages;

  /// License page legalese.
  ///
  /// In ar, this message translates to:
  /// **'© 2026 Itqan Applications\nرخصة GPL-3.0 أو أحدث'**
  String get aboutLegalese;

  /// Developer line under the version on the About screen.
  ///
  /// In ar, this message translates to:
  /// **'من Itqan Applications'**
  String get aboutDeveloper;

  /// About note.
  ///
  /// In ar, this message translates to:
  /// **'يعمل راسخ دون إنترنت، بلا حساب ولا تتبّع. لا يُرسل شيئًا إلا رسائل الإبلاغ التي ترسلها بنفسك.'**
  String get aboutPrivacy;

  /// Title of the daily reminder notification.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get reminderTitle;

  /// Reminder body: only new memorization; range is a formatted Quran range.
  ///
  /// In ar, this message translates to:
  /// **'حفظ: {range}'**
  String reminderNew(String range);

  /// Reminder body: only revision; ranges are formatted Quran ranges.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة: {ranges}'**
  String reminderRevise(String ranges);

  /// Reminder body: new memorization plus a number of revision tasks; countText is the formatted number.
  ///
  /// In ar, this message translates to:
  /// **'حفظ: {range}، و{count, plural, =1{مراجعة} =2{مراجعتان} few{{countText} مراجعات} many{{countText} مراجعة} other{{countText} مراجعة}}'**
  String reminderNewAndRevisions(String range, int count, String countText);

  /// Android notification channel description, shown in system settings.
  ///
  /// In ar, this message translates to:
  /// **'تذكير واحد في اليوم بورد الحفظ والمراجعة.'**
  String get reminderChannelDescription;

  /// One-line explanation before the system notification permission prompt.
  ///
  /// In ar, this message translates to:
  /// **'سيطلب الجهاز إذنًا لعرض الإشعارات، ولا يُستخدم إلا لهذا التذكير.'**
  String get notifyPermissionWhy;

  /// Shown when the user denies the notification permission.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالإشعارات، فبقي التذكير متوقفًا. يمكنك السماح بها لاحقًا من إعدادات الجهاز.'**
  String get notifyPermissionDenied;

  /// Settings note: reminders are on but the system blocks notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات متوقفة لراسخ في إعدادات الجهاز، فلن يصل التذكير.'**
  String get notifyBlocked;

  /// Title of the problem report page and its row in More and About.
  ///
  /// In ar, this message translates to:
  /// **'الإبلاغ عن مشكلة أو اقتراح'**
  String get feedbackTitle;

  /// Intro on the problem report page.
  ///
  /// In ar, this message translates to:
  /// **'تصل رسالتك إلى المطوّر. لا يُرسل شيء إلا حين تضغط «إرسال».'**
  String get feedbackIntro;

  /// Heading above the report kind choice.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get feedbackKind;

  /// Report kind: a bug.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة'**
  String get feedbackKindBug;

  /// Report kind: a suggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get feedbackKindSuggestion;

  /// Report kind: anything else.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get feedbackKindOther;

  /// Label of the report message field.
  ///
  /// In ar, this message translates to:
  /// **'رسالتك'**
  String get feedbackMessage;

  /// Hint in the report message field.
  ///
  /// In ar, this message translates to:
  /// **'ماذا حدث؟ وماذا كنت تتوقع؟'**
  String get feedbackMessageHint;

  /// Label of the optional reply email field.
  ///
  /// In ar, this message translates to:
  /// **'بريدك للرد (اختياري)'**
  String get feedbackEmail;

  /// Error under an invalid email address.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق من عنوان البريد'**
  String get feedbackEmailInvalid;

  /// Switch: attach the local error log to the report.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق سجل الأخطاء'**
  String get feedbackIncludeLog;

  /// Subtitle of the include-log switch.
  ///
  /// In ar, this message translates to:
  /// **'يساعدنا على معرفة سبب المشكلة'**
  String get feedbackIncludeLogHint;

  /// Note below the include-log switch.
  ///
  /// In ar, this message translates to:
  /// **'السجل تفاصيل تقنية فقط: نص الخطأ وموضعه وإصدار التطبيق والنظام. لا يحتوي خطتك ولا سجل وردك.'**
  String get feedbackLogHint;

  /// Expander showing the exact report payload.
  ///
  /// In ar, this message translates to:
  /// **'عرض ما سيُرسل'**
  String get feedbackPreview;

  /// Number of queued reports.
  ///
  /// In ar, this message translates to:
  /// **'رسائل بانتظار الإرسال: {countText}'**
  String feedbackPending(String countText);

  /// Button: send the report.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get feedbackSend;

  /// Snack bar after the report was delivered.
  ///
  /// In ar, this message translates to:
  /// **'وصلت رسالتك، شكرًا لك.'**
  String get feedbackSent;

  /// Snack bar when the report could not be sent yet.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت رسالتك، وستُرسل حين يتوفّر الاتصال.'**
  String get feedbackQueued;

  /// Snack bar when too many reports were sent recently.
  ///
  /// In ar, this message translates to:
  /// **'أرسلت عدة رسائل في الساعة الأخيرة. حاول مرة أخرى بعد قليل.'**
  String get feedbackRateLimited;

  /// About credits: where problem reports go.
  ///
  /// In ar, this message translates to:
  /// **'رسائل الإبلاغ'**
  String get aboutCreditReports;

  /// About credits: problem reports hint.
  ///
  /// In ar, this message translates to:
  /// **'تُستقبل عبر GlitchTip، وهي خدمة مفتوحة المصدر.'**
  String get aboutCreditReportsHint;

  /// About note shown only in beta builds with an update source.
  ///
  /// In ar, this message translates to:
  /// **'هذه نسخة تجريبية تبحث عن التحديثات عبر Firebase App Distribution.'**
  String get aboutPrivacyBeta;

  /// Settings section heading.
  ///
  /// In ar, this message translates to:
  /// **'التحديثات'**
  String get updatesTitle;

  /// Switch: show a prompt when a new version is found.
  ///
  /// In ar, this message translates to:
  /// **'التنبيه بالتحديثات'**
  String get updatesPrompts;

  /// Settings row: check for a new version.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن تحديث الآن'**
  String get updatesCheckNow;

  /// When updates were last checked.
  ///
  /// In ar, this message translates to:
  /// **'آخر بحث: {date}'**
  String updatesLastCheck(String date);

  /// Settings row: the version the user chose to skip.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار المتجاوز: {version}'**
  String updatesSkipped(String version);

  /// Button: stop skipping that version.
  ///
  /// In ar, this message translates to:
  /// **'إظهاره مجددًا'**
  String get updatesShowSkipped;

  /// Note below the updates settings.
  ///
  /// In ar, this message translates to:
  /// **'نسخة تجريبية: تصل التحديثات عبر Firebase App Distribution، ويلزم تسجيل الدخول بحساب المختبِر مرة واحدة.'**
  String get updatesNote;

  /// Result of a manual update check.
  ///
  /// In ar, this message translates to:
  /// **'لديك أحدث إصدار.'**
  String get updatesUpToDate;

  /// Result of a failed update check.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر البحث عن تحديث الآن. حاول لاحقًا.'**
  String get updatesCheckFailed;

  /// Result when the tester did not sign in.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول بحساب المختبِر لتصلك التحديثات.'**
  String get updatesSignInNeeded;

  /// Result when there is no update source.
  ///
  /// In ar, this message translates to:
  /// **'التحديثات غير متاحة في هذه النسخة.'**
  String get updatesUnavailable;

  /// Shown while checking for updates.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ البحث…'**
  String get updatesChecking;

  /// Title of the update prompt.
  ///
  /// In ar, this message translates to:
  /// **'إصدار جديد متاح'**
  String get updateSheetTitle;

  /// Heading above the release notes.
  ///
  /// In ar, this message translates to:
  /// **'ما الجديد'**
  String get updateSheetNotes;

  /// Update prompt action.
  ///
  /// In ar, this message translates to:
  /// **'التحديث الآن'**
  String get updateNow;

  /// Update prompt action: ask again in 3 days.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني لاحقًا'**
  String get updateLater;

  /// Update prompt action: never prompt for this version.
  ///
  /// In ar, this message translates to:
  /// **'تخطّي هذا الإصدار'**
  String get updateSkip;

  /// Update prompt action: turn update prompts off.
  ///
  /// In ar, this message translates to:
  /// **'لا تسألني مجددًا'**
  String get updateNever;

  /// Snack bar after turning update prompts off.
  ///
  /// In ar, this message translates to:
  /// **'أُوقف التنبيه بالتحديثات. يمكنك تشغيله من الإعدادات.'**
  String get updateNeverDone;

  /// Snack bar after tapping Update now.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تنزيل التحديث…'**
  String get updateStarting;

  /// Snack bar when the update failed for another reason.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحديث الآن. يمكنك تثبيته من رسالة دعوة المختبِرين أو من تطبيق App Tester.'**
  String get updateStartFailed;

  /// Snack bar when the update download failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تنزيل التحديث. تحقّق من الاتصال وحاول مجددًا.'**
  String get updateDownloadFailed;

  /// Snack bar when the downloaded update was not installed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تثبيت التحديث. يمكنك تثبيته من رسالة دعوة المختبِرين أو من تطبيق App Tester.'**
  String get updateInstallFailed;

  /// Snack bar when the tester cancelled the update.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي التحديث. يمكنك المحاولة مجددًا في أي وقت.'**
  String get updateCancelled;

  /// Snack bar when finishing setup failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الإعداد. حاول مرة أخرى.'**
  String get onboardingSaveFailed;

  /// Settings note when scheduling the reminders failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر ضبط التذكير على هذا الجهاز. جرّب إرسال إشعار تجريبي، أو افتح إعدادات الإشعارات.'**
  String get notifyScheduleFailed;

  /// Settings row: show a test notification.
  ///
  /// In ar, this message translates to:
  /// **'إرسال إشعار تجريبي'**
  String get notifyTest;

  /// Subtitle of the test notification row.
  ///
  /// In ar, this message translates to:
  /// **'يظهر إشعار الآن، وآخر بعد دقيقة تقريبًا'**
  String get notifyTestHint;

  /// Title of the test notification.
  ///
  /// In ar, this message translates to:
  /// **'راسخ: إشعار تجريبي'**
  String get notifyTestTitle;

  /// Body of the test notification shown at once.
  ///
  /// In ar, this message translates to:
  /// **'هكذا يصلك التذكير اليومي.'**
  String get notifyTestBody;

  /// Body of the test notification scheduled a minute later.
  ///
  /// In ar, this message translates to:
  /// **'وصل الإشعار المجدول أيضًا، فالتذكير يعمل على جهازك.'**
  String get notifyTestLaterBody;

  /// Snack bar after sending the test notification.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل إشعار تجريبي. إن لم يصل الثاني خلال دقائق، فانظر «لا يصل التذكير؟».'**
  String get notifyTestSent;

  /// Snack bar when the test notification failed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسال الإشعار التجريبي.'**
  String get notifyTestFailed;

  /// Button: open the system notification settings for the app.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات'**
  String get notifyOpenSettings;

  /// Button: open the app's page in the system settings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التطبيق'**
  String get notifyOpenAppSettings;

  /// Settings note when the app is background-restricted.
  ///
  /// In ar, this message translates to:
  /// **'النظام يقيّد عمل راسخ في الخلفية، فقد لا يصل التذكير.'**
  String get notifyBackgroundRestricted;

  /// Settings row and sheet title: help when reminders do not arrive.
  ///
  /// In ar, this message translates to:
  /// **'لا يصل التذكير؟'**
  String get notifyHelpTitle;

  /// Help text about battery settings that block reminders.
  ///
  /// In ar, this message translates to:
  /// **'بعض الأجهزة توقف التطبيقات لتوفير البطارية، فيتأخر التذكير أو لا يصل. افتح إعدادات التطبيق، ثم البطارية، واسمح لراسخ بالعمل في الخلفية (في بعض الأجهزة: «تشغيل التطبيق» ثم «إدارة يدوية»). وتأكد في إعدادات الإشعارات أن إشعارات راسخ مفعّلة. فتح راسخ يعيد ضبط التذكيرات دائمًا.'**
  String get notifyHelpBody;

  /// Setup surah list: select every surah of this juz group.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل'**
  String get importSelectGroup;

  /// Setup surah list: clear every surah of this juz group.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التحديد'**
  String get importClearGroup;

  /// Setup surah search found nothing.
  ///
  /// In ar, this message translates to:
  /// **'لا سورة بهذا الاسم أو الرقم'**
  String get importNoMatch;

  /// Screen reader label of a juz cell in setup.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {n}، يبدأ بسورة {name}'**
  String juzCellStart(String n, String name);

  /// Setup strength step subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر لكل جزء أو سورة: متقن أم يحتاج مراجعة. ما يحتاج مراجعة يأتي أولًا في المراجعة.'**
  String get strengthSubtitle;

  /// Setup strength step: heading above the mark-all cards.
  ///
  /// In ar, this message translates to:
  /// **'للكل مرة واحدة'**
  String get strengthAll;

  /// Setup strength step: heading above the per-portion list.
  ///
  /// In ar, this message translates to:
  /// **'أو لكل جزء على حدة'**
  String get strengthEach;

  /// Setup strength step: counts per strength.
  ///
  /// In ar, this message translates to:
  /// **'متقن: {solid}، يحتاج مراجعة: {weak}'**
  String strengthSummary(String solid, String weak);

  /// Setup: title of the recommended plan step.
  ///
  /// In ar, this message translates to:
  /// **'خطة مقترحة لك'**
  String get recommendedTitle;

  /// Setup: subtitle of the recommended plan step.
  ///
  /// In ar, this message translates to:
  /// **'بنيناها من إجاباتك لتبدأ مباشرة.'**
  String get recommendedSubtitle;

  /// Setup: note below the recommended plan.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تعديل الخطة في أي وقت من «الخطة».'**
  String get recommendedLater;

  /// Setup: accept the recommended plan.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد هذه الخطة'**
  String get recommendedUse;

  /// Setup: choose another preset or a custom plan instead.
  ///
  /// In ar, this message translates to:
  /// **'تخصيص'**
  String get recommendedPersonalize;

  /// Name of the recommended plan that revises everything at a juz a day.
  ///
  /// In ar, this message translates to:
  /// **'جزء كل يوم'**
  String get planJuzPerDay;

  /// Setup: why the starter plan is recommended.
  ///
  /// In ar, this message translates to:
  /// **'لأنك تحفظ جديدًا: حفظ يومي، ومراجعة قريبة لما حفظته حديثًا، ومراجعة بعيدة للباقي.'**
  String get recommendedWhyStarter;

  /// Setup: why the weekly khatm is recommended.
  ///
  /// In ar, this message translates to:
  /// **'لأنك تراجع فقط وما تحفظه ليس كثيرًا: تمرّ عليه كله كل أسبوع.'**
  String get recommendedWhyWeekly;

  /// Setup: why a juz a day is recommended.
  ///
  /// In ar, this message translates to:
  /// **'لأنك تراجع فقط: جزء كل يوم، فتمرّ على كل ما تحفظه في أيام بعدد أجزائه.'**
  String get recommendedWhyJuz;

  /// Setup: why the monthly khatm is recommended.
  ///
  /// In ar, this message translates to:
  /// **'لأنك تحفظ القرآن أو أكثره: ختمة كل شهر، نحو جزء في اليوم.'**
  String get recommendedWhyMonthly;

  /// Setup: recommended plan when nothing is memorized and no new memorization.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدّد ما تحفظه بعد. تظهر المراجعة حين تضيفه من «التقدّم».'**
  String get recommendedWhyNothing;

  /// App tour: step counter.
  ///
  /// In ar, this message translates to:
  /// **'{n} من {total}'**
  String tourStepOf(String n, String total);

  /// App tour: end the tour now.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ الجولة'**
  String get tourSkip;

  /// App tour: next step.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get tourNext;

  /// App tour: last step button.
  ///
  /// In ar, this message translates to:
  /// **'فهمت'**
  String get tourDone;

  /// App tour: title of the step about today's tasks.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get tourTaskTitle;

  /// App tour: today's tasks and their actions.
  ///
  /// In ar, this message translates to:
  /// **'يقترح راسخ كل يوم ما تحفظه وما تراجعه. «تم» يسجّل ما أنجزته، و«تعديل» يغيّر المقطع إن قرأت غيره، و«ليس اليوم» يؤجّله دون حرج.'**
  String get tourTaskBody;

  /// App tour: title of the step about the day strip.
  ///
  /// In ar, this message translates to:
  /// **'شريط الأيام'**
  String get tourDaysTitle;

  /// App tour: the day strip.
  ///
  /// In ar, this message translates to:
  /// **'الأيام الماضية تُظهر ما أنجزته، والقادمة ما هو مخطّط. اضغط يومًا لتراه أو تعدّله، أو لتجعله يوم راحة.'**
  String get tourDaysBody;

  /// App tour: the Progress tab.
  ///
  /// In ar, this message translates to:
  /// **'خريطة حفظك بالسور والأجزاء والأحزاب، وإحصاءاتك.'**
  String get tourProgressBody;

  /// App tour: the Plan tab.
  ///
  /// In ar, this message translates to:
  /// **'خطتك بكلمات واضحة. من هنا تغيّر مقدار الحفظ وقواعد المراجعة وأيام الراحة.'**
  String get tourPlanBody;

  /// App tour: the More tab.
  ///
  /// In ar, this message translates to:
  /// **'السجل والإعدادات والتذكير والنسخ الاحتياطي. ومن هنا تعيد هذه الجولة متى شئت.'**
  String get tourMoreBody;

  /// More: row that starts the app tour again.
  ///
  /// In ar, this message translates to:
  /// **'إعادة جولة التعريف'**
  String get tourReplay;

  /// Setup and mark-memorized page: card that selects the whole Quran.
  ///
  /// In ar, this message translates to:
  /// **'أحفظ القرآن كاملًا'**
  String get importWholeTitle;

  /// Hint under the whole-Quran card.
  ///
  /// In ar, this message translates to:
  /// **'تُحدَّد الأجزاء كلها دفعة واحدة، ويمكنك بعدها إلغاء ما شئت.'**
  String get importWholeHint;

  /// Selection summary when the whole Quran is selected; inserted into importSelected.
  ///
  /// In ar, this message translates to:
  /// **'القرآن كاملًا'**
  String get importWholeQuran;

  /// Setup: why the recommended plan, when the whole Quran is memorized.
  ///
  /// In ar, this message translates to:
  /// **'لأنك تحفظ القرآن كاملًا: ختمة كل شهر، نحو جزء في اليوم.'**
  String get recommendedWhyHafiz;

  /// Plan: new-memorization section once the whole Quran is memorized.
  ///
  /// In ar, this message translates to:
  /// **'أتممت حفظ القرآن، فخطتك الآن للمراجعة.'**
  String get planWholeMemorized;

  /// Plan: button that turns off new memorization once the whole Quran is memorized.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الحفظ الجديد'**
  String get planNewTurnOff;

  /// Plan summary with no rules, when the whole Quran is memorized.
  ///
  /// In ar, this message translates to:
  /// **'لا قواعد بعد. أضف قاعدة مراجعة.'**
  String get summaryEmptyRevision;

  /// Home-screen widget, small size: under the big count of tasks left.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ اليوم'**
  String get widgetLeftToday;

  /// Home-screen widget, small size: after the big count of tasks left, e.g. «٢ من ٣». Number is formatted.
  ///
  /// In ar, this message translates to:
  /// **'من {total}'**
  String widgetOfTotal(String total);

  /// Home-screen widget: tasks done out of all, e.g. «٣ من ٣». Numbers are formatted.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String widgetCount(String done, String total);

  /// Home-screen widget: more tasks than shown, e.g. «و١ أخرى». Number is formatted.
  ///
  /// In ar, this message translates to:
  /// **'و{count} أخرى'**
  String widgetMoreTasks(String count);

  /// Home-screen widget when its saved data is too old to show.
  ///
  /// In ar, this message translates to:
  /// **'افتح التطبيق لعرض ورد اليوم.'**
  String get widgetStale;

  /// Large home-screen widget footer: label of the next day's task when it is tomorrow. Starts the line (capitalized in English).
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get widgetTomorrow;

  /// Home-screen widget title when the widget is only two cells wide, where the full title (todayWird) does not fit in English.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get widgetTodayShort;

  /// Progress home-screen widget: title.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get widgetProgressTitle;

  /// Progress widget header: memorized pages out of the mushaf's, e.g. «٢٥٤ من ٦٠٤ صفحات». Both are formatted; total already has its unit.
  ///
  /// In ar, this message translates to:
  /// **'{memorized} من {total}'**
  String widgetProgressPages(String memorized, String total);

  /// Progress widget, bar style: after the big percentage, e.g. «٤٢٪ من المصحف محفوظ».
  ///
  /// In ar, this message translates to:
  /// **'من المصحف محفوظ'**
  String get widgetProgressShareMemorized;

  /// Progress widget: screen reader description of the chart. states is the list of states with their pages, joined by widgetListSeparator.
  ///
  /// In ar, this message translates to:
  /// **'حال المحفوظ: {states}'**
  String widgetProgressChart(String states);

  /// Separator between items of a spoken list (Arabic comma and a space).
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get widgetListSeparator;

  /// Progress widget: screen reader description of the empty chart, when nothing is memorized.
  ///
  /// In ar, this message translates to:
  /// **'لا محفوظ بعد'**
  String get widgetProgressNothing;

  /// Progress widget, wide, when nothing is memorized.
  ///
  /// In ar, this message translates to:
  /// **'لم تحدّد ما تحفظه بعد. حدّده مرة واحدة ليظهر تقدّمك هنا.'**
  String get widgetProgressEmpty;

  /// Progress widget, two cells wide, when nothing is memorized.
  ///
  /// In ar, this message translates to:
  /// **'ليظهر تقدّمك هنا، حدّد ما تحفظه من المصحف.'**
  String get widgetProgressEmptyShort;

  /// Progress widget button when nothing is memorized; opens the mark-memorized page.
  ///
  /// In ar, this message translates to:
  /// **'حدّد ما تحفظه'**
  String get widgetProgressAction;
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
