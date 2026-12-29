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

  @override
  String get trackNew => 'حفظ جديد';

  @override
  String get trackNear => 'مراجعة قريبة';

  @override
  String get trackFar => 'مراجعة بعيدة';

  @override
  String get trackNameNew => 'الحفظ الجديد';

  @override
  String get trackNameNear => 'المراجعة القريبة';

  @override
  String get trackNameFar => 'المراجعة البعيدة';

  @override
  String get eventRevisedFree => 'مراجعة حرة';

  @override
  String get eventImported => 'محفوظ سابقًا';

  @override
  String get eventImportedWeak => 'محفوظ سابقًا، يحتاج مراجعة';

  @override
  String get eventUnmarked => 'أُزيل من المحفوظ';

  @override
  String eventSkipped(String track) {
    return 'ليس اليوم: $track';
  }

  @override
  String get todayOptions => 'خيارات اليوم';

  @override
  String get menuRestFull => 'راحة كاملة اليوم';

  @override
  String get menuRestFullHint => 'لا حفظ ولا مراجعة';

  @override
  String get menuRestNoNew => 'بلا حفظ جديد اليوم';

  @override
  String get menuRestNoNewHint => 'المراجعة مستمرة';

  @override
  String get menuRestUndo => 'إلغاء الراحة';

  @override
  String get menuLog => 'تسجيل حفظ أو مراجعة يدويًا';

  @override
  String get todayWird => 'ورد اليوم';

  @override
  String todayRemaining(String left, String total) {
    return 'متبقٍ $left من $total';
  }

  @override
  String get todayAllDoneShort => 'تمّ الكل';

  @override
  String get todayAllDone => 'اكتمل ورد اليوم. بارك الله فيك.';

  @override
  String get todayNothingPlanned => 'لا مهام مقترحة اليوم.';

  @override
  String get todayNothingPlannedHint =>
      'حدّد ما تحفظه من «التقدّم»، أو فعّل الحفظ الجديد من «الخطة».';

  @override
  String get todayNoPlan => 'لا خطة بعد';

  @override
  String get todayNoPlanBody =>
      'أنشئ خطة بسيطة في دقيقة، ويمكنك تعديلها متى شئت.';

  @override
  String get todaySetUpPlan => 'إعداد الخطة';

  @override
  String get restDayTitle => 'يوم راحة';

  @override
  String get restDayBody => 'لا مهام اليوم. الخطة تنتظرك، ونكمل حين تعود.';

  @override
  String restNextUp(String day) {
    return 'التالي: $day';
  }

  @override
  String get restTomorrow => 'غدًا';

  @override
  String get restRecordPrompt => 'راجعت شيئًا اليوم؟ سجّله';

  @override
  String get restRecorded => 'ما سجّلته اليوم';

  @override
  String get restNoNewBanner => 'اليوم بلا حفظ جديد، والمراجعة مستمرة.';

  @override
  String get undo => 'تراجع';

  @override
  String get taskDone => 'تم';

  @override
  String get taskAdjust => 'تعديل';

  @override
  String get taskNotToday => 'ليس اليوم';

  @override
  String get taskWhyNew => 'مقترح';

  @override
  String taskWhyFar(String day, String length) {
    return 'اليوم $day من $length';
  }

  @override
  String taskWhyFarCycle(String cycle) {
    return 'الدورة $cycle';
  }

  @override
  String selectorMemDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $n يوم حفظ',
      few: 'آخر $n أيام حفظ',
      two: 'آخر يومَي حفظ',
      one: 'آخر يوم حفظ',
    );
    return '$_temp0';
  }

  @override
  String selectorCalDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $n يومًا',
      few: 'آخر $n أيام',
      two: 'آخر يومين',
      one: 'آخر يوم',
    );
    return '$_temp0';
  }

  @override
  String selectorLastPages(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $n صفحة',
      few: 'آخر $n صفحات',
      two: 'آخر صفحتين',
      one: 'آخر صفحة',
    );
    return '$_temp0';
  }

  @override
  String skippedLine(String track) {
    return 'أُجّلت $track إلى ما بعد اليوم.';
  }

  @override
  String skipTitle(String track) {
    return 'تأجيل $track؟';
  }

  @override
  String get skipBodyNew =>
      'لا بأس. يبدأ اقتراح الغد من حيث توقفت، ولا يتراكم عليك شيء.';

  @override
  String get skipBodyNear =>
      'تبقى هذه الآيات «قيد التثبيت» في الخريطة حتى تراجعها مرة، ثم تنتقل إلى المراجعة البعيدة كالمعتاد.';

  @override
  String get skipBodyFarShift =>
      'بحسب خطتك (أزِح الجدول): تكمل غدًا من حيث توقفت، وتنتهي الدورة بعد موعدها بيوم.';

  @override
  String get skipBodyFarSpread =>
      'بحسب خطتك (وزّع الباقي): تكمل غدًا من حيث توقفت، ويُوزَّع الباقي على ما بقي من أيام الدورة.';

  @override
  String get skipBodyFarSkip =>
      'بحسب خطتك (تخطَّ): يُترك ورد اليوم للدورة القادمة، وتكمل غدًا من موضع الغد.';

  @override
  String get skipConfirm => 'نعم، ليس اليوم';

  @override
  String get adjustTitleNew => 'ماذا حفظت فعلًا؟';

  @override
  String get adjustTitleRevision => 'ماذا راجعت فعلًا؟';

  @override
  String adjustSuggested(String range) {
    return 'المقترح كان $range. سجّل ما أنجزته، قلّ أو كثر.';
  }

  @override
  String get dayDone => 'ما أُنجز';

  @override
  String get dayPlanned => 'مخطّط وقابل للتغيير';

  @override
  String get dayEmpty => 'لم يُسجَّل شيء في هذا اليوم.';

  @override
  String get dayNothingPlanned => 'لا شيء مقترح لهذا اليوم.';

  @override
  String get dayNoPreview => 'لا معاينة لهذا اليوم بعد.';

  @override
  String get dayMakeRest => 'اجعله يوم راحة';

  @override
  String get dayCancelRest => 'إلغاء يوم الراحة';

  @override
  String get dayRestFromPlan => 'يوم راحة بحسب خطتك.';

  @override
  String get dayAdd => 'إضافة';

  @override
  String get dayBackToToday => 'العودة إلى اليوم';

  @override
  String get entryEdit => 'تعديل المقطع';

  @override
  String get entryDelete => 'حذف';

  @override
  String get entryDeleted => 'حُذف السجل.';

  @override
  String get entryMenu => 'خيارات السجل';

  @override
  String get logTitle => 'تسجيل يدوي';

  @override
  String get logMemorized => 'حفظ';

  @override
  String get logRevised => 'مراجعة';

  @override
  String get daysLabel => 'الأيام';

  @override
  String onboardingStep(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingBack => 'رجوع';

  @override
  String get onboardingSkip => 'تخطَّ';

  @override
  String get onboardingFinish => 'ابدأ';

  @override
  String get welcomeTagline =>
      'رفيق هادئ لحفظ القرآن ومراجعته. يقترح، ولا يُلزم.';

  @override
  String get welcomeLanguage => 'اللغة';

  @override
  String get welcomeStart => 'ابدأ الإعداد';

  @override
  String get welcomeSkipSetup => 'تخطَّ الإعداد';

  @override
  String get welcomeHint =>
      'بضع أسئلة قصيرة لنقترح عليك خطة. كل خطوة اختيارية، وكل شيء قابل للتعديل لاحقًا.';

  @override
  String get importTitle => 'ماذا تحفظ من قبل؟';

  @override
  String get importSubtitle =>
      'حدّد ما تحفظه الآن لندخله في المراجعة. لا حاجة للدقة؛ يمكنك التعديل في أي وقت.';

  @override
  String get importByJuz => 'بالأجزاء';

  @override
  String get importBySurah => 'بالسور';

  @override
  String get importCustom => 'تحديد بالصفحات أو بمقطع مخصّص';

  @override
  String get importCustomTitle => 'مقطع تحفظه';

  @override
  String get importStrengthTitle => 'كيف حال ما تحفظه؟';

  @override
  String get importSolid => 'متقن';

  @override
  String get importSolidHint => 'يدخل المراجعة البعيدة';

  @override
  String get importWeak => 'يحتاج مراجعة';

  @override
  String get importWeakHint => 'يُعطى أولوية أولًا';

  @override
  String get importNone => 'لم أحفظ شيئًا بعد';

  @override
  String get importNothing => 'لم تحدّد شيئًا بعد';

  @override
  String importSelected(String parts) {
    return 'محدّد: $parts';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n جزء',
      many: '$n جزءًا',
      few: '$n أجزاء',
      two: 'جزءان',
      one: 'جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سورة',
      many: '$n سورة',
      few: '$n سور',
      two: 'سورتان',
      one: 'سورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String rangeCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مقطع',
      many: '$n مقطعًا',
      few: '$n مقاطع',
      two: 'مقطعان',
      one: 'مقطع واحد',
    );
    return '$_temp0';
  }

  @override
  String juzCell(String n) {
    return 'الجزء $n';
  }

  @override
  String surahCell(String n, String name) {
    return 'السورة $n، $name';
  }

  @override
  String get removeRange => 'إزالة';

  @override
  String get newTitle => 'هل تحفظ جديدًا؟';

  @override
  String get newSubtitle =>
      'نقترح عليك كل يوم مقدارًا تحفظه، وتؤكّد أنت ما حفظته فعلًا.';

  @override
  String get newYes => 'نعم';

  @override
  String get newYesHint => 'أحفظ مقدارًا كل يوم';

  @override
  String get newNo => 'ليس الآن';

  @override
  String get newNoHint => 'أراجع ما أحفظه فقط';

  @override
  String get newUnitAyahs => 'آيات';

  @override
  String get newUnitPages => 'صفحات';

  @override
  String get newAmount => 'المقدار اليومي';

  @override
  String get newStart => 'أول ورد';

  @override
  String get newChangeStart => 'تغيير البداية';

  @override
  String get newStartTitle => 'من أين تبدأ؟';

  @override
  String get presetTitle => 'كيف تحب أن تراجع؟';

  @override
  String get presetSubtitle =>
      'اختر نقطة بداية. كل شيء قابل للتعديل لاحقًا من «الخطة».';

  @override
  String get presetStarter => 'للمبتدئ';

  @override
  String presetStarterDesc(String near, String week, String cycle) {
    return 'مراجعة آخر $near أيام حفظ يوميًا، والجمعة لمراجعة آخر $week أيام، والباقي كل $cycle يومًا.';
  }

  @override
  String get presetSsm => 'جديد، قريب، بعيد';

  @override
  String presetSsmDesc(String pages, String amount) {
    return 'صفحة جديدة يوميًا، ومراجعة آخر $pages صفحة، و$amount صفحة يوميًا من القديم.';
  }

  @override
  String get presetWeekly => 'ختمة أسبوعية';

  @override
  String presetWeeklyDesc(String days) {
    return 'للحافظ: مراجعة كل المحفوظ في $days أيام.';
  }

  @override
  String get presetMonthly => 'ختمة شهرية';

  @override
  String presetMonthlyDesc(String days) {
    return 'للحافظ: مراجعة كل المحفوظ في $days يومًا، جزء يوميًا تقريبًا.';
  }

  @override
  String get presetCustom => 'مخصّص';

  @override
  String get presetCustomDesc => 'ابدأ من الصفر وابنِ قواعدك بنفسك.';

  @override
  String get presetTypicalDay => 'يوم نموذجي';

  @override
  String get presetPreviewCustom => 'بحسب قواعدك';

  @override
  String get presetPreviewEmpty =>
      'لا مهام بعد. حدّد ما تحفظه أو فعّل الحفظ الجديد.';

  @override
  String get trackShortNew => 'حفظ';

  @override
  String get trackShortNear => 'قريبة';

  @override
  String get trackShortFar => 'بعيدة';

  @override
  String get restTitle => 'أيام الراحة';

  @override
  String get restSubtitle =>
      'في أيام الراحة لا حفظ ولا مراجعة. يمكنك إضافة المزيد لاحقًا من «الخطة».';

  @override
  String get notifyTitle => 'التذكير اليومي';

  @override
  String get notifySubtitle =>
      'تذكير واحد في اليوم بالوقت الذي تختاره، ولا تذكير في أيام الراحة أو بعد إتمام الورد.';

  @override
  String get notifyEnabled => 'ذكّرني كل يوم';

  @override
  String get notifyTime => 'الوقت';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get stateNotStarted => 'لم يبدأ';

  @override
  String get statePartial => 'جزئي';

  @override
  String get stateConsolidating => 'قيد التثبيت';

  @override
  String get stateEstablished => 'راسخ';

  @override
  String get stateDue => 'يحتاج مراجعة';

  @override
  String get mapBySurah => 'سورة';

  @override
  String get mapByJuz => 'جزء';

  @override
  String get mapByHizb => 'حزب';

  @override
  String surahUnit(String name) {
    return 'سورة $name';
  }

  @override
  String hizbCell(String n) {
    return 'الحزب $n';
  }

  @override
  String mapCellLabel(String name, String state) {
    return '$name، $state';
  }

  @override
  String mapShowOnly(String state) {
    return 'إظهار «$state» فقط';
  }

  @override
  String summaryJuz(String percent) {
    return 'جزء محفوظ ($percent٪)';
  }

  @override
  String get summaryConsolidating => 'صفحات قيد التثبيت';

  @override
  String get summaryDue => 'صفحات تحتاج مراجعة';

  @override
  String get statsDetailed => 'الإحصاءات التفصيلية';

  @override
  String get unitMemorizedPart => 'المحفوظ منها';

  @override
  String get unitMemorizedOn => 'الحفظ';

  @override
  String get unitLastRevised => 'آخر مراجعة';

  @override
  String get unitNextPlanned => 'المراجعة التالية';

  @override
  String get unitNotYet => 'لا شيء بعد';

  @override
  String unitNotPlanned(String days) {
    return 'ليست في خطة الأيام الـ$days القادمة';
  }

  @override
  String get relToday => 'اليوم';

  @override
  String get relYesterday => 'أمس';

  @override
  String get relTomorrow => 'غدًا';

  @override
  String relDaysAgo(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $n يومًا',
      few: 'قبل $n أيام',
      two: 'قبل يومين',
    );
    return '$_temp0';
  }

  @override
  String relInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $n يومًا',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
    );
    return '$_temp0';
  }

  @override
  String dateWithRelative(String date, String relative) {
    return '$date ($relative)';
  }

  @override
  String get unitMarkRevised => 'روجعت اليوم';

  @override
  String get unitMarkMemorized => 'تحديد كمحفوظ';

  @override
  String get unitMarkNotMemorized => 'ليست محفوظة';

  @override
  String get progressEmpty => 'حدّد ما تحفظه لتظهر خريطتك هنا.';

  @override
  String get progressEmptyAction => 'تحديد المحفوظ';

  @override
  String get reminderWipedNote => 'قد يكون هاتفك يوقف تذكيرات راسخ.';

  @override
  String get reminderWipedAction => 'ماذا أفعل؟';

  @override
  String get unitRevisedDone => 'سُجّلت المراجعة.';

  @override
  String get unitMemorizedDone => 'أُضيف إلى المحفوظ.';

  @override
  String get unitUnmarkedDone => 'أُزيل من المحفوظ.';

  @override
  String get unitMarkNeedsRevision => 'يحتاج مراجعة';

  @override
  String get unitNeedsRevisionDone => 'عُلِّم أنه يحتاج مراجعة.';

  @override
  String get unitHowKnownTitle => 'كيف تحفظه؟';

  @override
  String get unitKnownNew => 'حفظته الآن';

  @override
  String get unitKnownNewHint => 'يبقى في المراجعة القريبة حتى يثبت.';

  @override
  String get unitKnownSolid => 'راسخ';

  @override
  String get unitKnownSolidHint => 'تحفظه جيدًا، فيدخل المراجعة البعيدة.';

  @override
  String get unitKnownWeak => 'يحتاج مراجعة';

  @override
  String get unitKnownWeakHint =>
      'تحفظه لكنه يحتاج مراجعة، فيظهر كذلك حتى تراجعه.';

  @override
  String get statsTitle => 'الإحصاءات';

  @override
  String get statsTotalTitle => 'المحفوظ';

  @override
  String get statsTotalSubtitle => 'كل ما حفظته أو حدّدته كمحفوظ.';

  @override
  String statsAyahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آية',
      few: 'آيات',
      two: 'آيتان',
      one: 'آية',
    );
    return '$_temp0';
  }

  @override
  String statsPages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صفحة',
      few: 'صفحات',
      two: 'صفحتان',
      one: 'صفحة',
    );
    return '$_temp0';
  }

  @override
  String get statsShare => 'من المصحف';

  @override
  String get statsJuz => 'جزء تقريبًا';

  @override
  String percent(String value) {
    return '$value٪';
  }

  @override
  String get statsActivityTitle => 'النشاط في الأسابيع الأخيرة';

  @override
  String get statsActivitySubtitle => 'الصفحات التي حفظتها وراجعتها كل أسبوع.';

  @override
  String statsThisWeek(String pages) {
    return 'هذا الأسبوع: $pages';
  }

  @override
  String get statsThisWeekNone => 'لا شيء مسجّل هذا الأسبوع بعد.';

  @override
  String statsWeekLabel(String date, String memorized, String revised) {
    return 'أسبوع $date: حفظ $memorized، مراجعة $revised';
  }

  @override
  String get statsRevision => 'مراجعة';

  @override
  String get statsStatesTitle => 'حال المحفوظ';

  @override
  String get statsStatesSubtitle => 'بالصفحات، من المصحف كله.';

  @override
  String get statsStatesInfo =>
      '«قيد التثبيت»: حُفظ حديثًا وما زال في المراجعة القريبة. «راسخ»: ثبت ويُراجع في موعده. «يحتاج مراجعة»: مرّت عليه مدة أطول من دورته، أو علّمته كذلك.';

  @override
  String get statsEstimateTitle => 'التاريخ المتوقع للختم';

  @override
  String get statsEstimateInfo =>
      'تقدير تقريبي بحسب مقدار الحفظ اليومي في خطتك، دون أيام الراحة. ليس موعدًا ملزمًا.';

  @override
  String statsEstimateDate(String date) {
    return 'بالمقدار الحالي تختم حفظ المصحف نحو $date.';
  }

  @override
  String get statsEstimateOff => 'فعّل الحفظ الجديد في الخطة لترى تقديرًا.';

  @override
  String get statsEstimateDone => 'حفظت المصحف كله. بارك الله فيك.';

  @override
  String get statsEstimateFar => 'المقدار الحالي صغير جدًا لتقدير قريب.';

  @override
  String get statsEstimateHidden =>
      'مخفي حاليًا. يعطيك تاريخًا تقريبيًا لختم حفظ المصحف بحسب خطتك.';

  @override
  String get statsEstimateShow => 'إظهار التقدير';

  @override
  String get statsEstimateConfirmTitle => 'إظهار التاريخ المتوقع؟';

  @override
  String statsEstimateConfirmBody(String more, String section) {
    return 'هذا التاريخ تقدير فقط بحسب مقدار الحفظ اليومي في خطتك الحالية، ويتغيّر إذا تغيّرت الخطة أو سير حفظك. ليس موعدًا ملزمًا.\n\nيمكنك إخفاؤه متى شئت من «$more» ضمن «$section».';
  }

  @override
  String get statsEstimateConfirmAction => 'إظهار';

  @override
  String get listAndSeparator => ' و';

  @override
  String get listAndLast => ' و';

  @override
  String get clauseJoin => '، و';

  @override
  String get cadenceDaily => 'كل يوم';

  @override
  String everyWeekdays(String days) {
    return 'كل $days';
  }

  @override
  String weekdayIndefinite(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'اثنين',
      '2': 'ثلاثاء',
      '3': 'أربعاء',
      '4': 'خميس',
      '5': 'جمعة',
      '6': 'سبت',
      '7': 'أحد',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthDaysPhrase(String days, String calendar) {
    return 'يوم $days من كل شهر $calendar';
  }

  @override
  String get calendarHijri => 'هجري';

  @override
  String get calendarGregorian => 'ميلادي';

  @override
  String get poolEstablished => 'كل المحفوظ الراسخ';

  @override
  String get poolAllMemorized => 'كل ما حفظته';

  @override
  String get poolEstablishedObject => 'المحفوظ الراسخ';

  @override
  String get poolAllObject => 'كل ما حفظته';

  @override
  String sizingCycle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دورة كل $n يومًا',
      few: 'دورة كل $n أيام',
      two: 'دورة كل يومين',
      one: 'دورة كل يوم',
    );
    return '$_temp0';
  }

  @override
  String sizingAmount(String pages) {
    return '$pages في كل يوم مراجعة';
  }

  @override
  String ruleNearSubtitle(String cadence) {
    return '$cadence، مراجعة قريبة';
  }

  @override
  String twoParts(String first, String second) {
    return '$first، $second';
  }

  @override
  String summaryReviseDays(String phrase) {
    return 'راجع ما حفظته في $phrase';
  }

  @override
  String summaryRevisePages(String phrase) {
    return 'راجع $phrase حفظتها';
  }

  @override
  String summaryMemorize(String amount) {
    return 'احفظ نحو $amount';
  }

  @override
  String summaryLabel(String text) {
    return '$text:';
  }

  @override
  String sentence(String text) {
    return '$text.';
  }

  @override
  String get summaryPoolEstablished => 'الباقي';

  @override
  String get summaryPoolAll => 'كل المحفوظ';

  @override
  String summaryCycle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مرة كل $n يومًا',
      few: 'مرة كل $n أيام',
      two: 'مرة كل يومين',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String summaryAmount(String pages) {
    return '$pages في كل يوم مراجعة';
  }

  @override
  String summaryAbout(String pages) {
    return 'نحو $pages يوميًا';
  }

  @override
  String get summaryRest => 'راحة';

  @override
  String get summaryRestNewOnly => 'بلا حفظ جديد';

  @override
  String get summaryEmpty =>
      'لا قواعد بعد. فعّل الحفظ الجديد أو أضف قاعدة مراجعة.';

  @override
  String dateSpan(String from, String to) {
    return '$from إلى $to';
  }

  @override
  String hijriDaySpan(String from, String to, String month) {
    return '$from إلى $to $month';
  }

  @override
  String get restWeekly => 'أسبوعي';

  @override
  String get restOnce => 'مرة واحدة';

  @override
  String get restMonthly => 'كل شهر';

  @override
  String get restYearly => 'كل سنة';

  @override
  String get missedShift => 'أزِح الجدول';

  @override
  String get missedShiftHint =>
      'تكمل من حيث توقفت، وتنتهي الدورة لاحقًا قليلًا.';

  @override
  String get missedSpread => 'وزّع على بقية الدورة';

  @override
  String get missedSpreadHint =>
      'يزيد مقدار الأيام القادمة قليلًا لتنتهي في موعدها.';

  @override
  String get missedSkip => 'تخطَّ';

  @override
  String get missedSkipHint => 'يُترك الجزء الفائت لهذه الدورة، وتمضي.';

  @override
  String get boundaryAyah => 'المقدار تمامًا';

  @override
  String get boundaryAyahHint => 'بلا تقريب، وقد ينتهي الورد وسط صفحة.';

  @override
  String get boundaryPage => 'نهاية الصفحة';

  @override
  String get boundaryPageHint => 'أقرب نهاية صفحة.';

  @override
  String get boundaryRub => 'نهاية الربع';

  @override
  String get boundaryRubHint => 'أقرب نهاية ربع حزب.';

  @override
  String get boundaryHizb => 'نهاية الحزب';

  @override
  String get boundaryHizbHint => 'أقرب نهاية حزب، فيتفاوت المقدار أكثر.';

  @override
  String get boundarySurah => 'نهاية السورة';

  @override
  String get boundarySurahHint =>
      'أقرب نهاية سورة، والسور الطويلة تُقسم عند نهاية صفحة.';

  @override
  String previewDayEmpty(String date) {
    return '$date: لا مهام';
  }

  @override
  String previewDay(String date, String parts) {
    return '$date: $parts';
  }

  @override
  String get done => 'تم';

  @override
  String get planNewTitle => 'الحفظ الجديد';

  @override
  String get planNewSubtitle =>
      'مقدار تقريبي نقترحه كل يوم. تسجّل بعدها ما حفظته فعلًا.';

  @override
  String get planNewEnabled => 'اقترح حفظًا جديدًا كل يوم';

  @override
  String get planNewAmount => 'المقدار اليومي المقترح';

  @override
  String get planNewOff => 'متوقف';

  @override
  String get planBoundaryTitle => 'حدود المقاطع';

  @override
  String get planBoundarySubtitle => 'أين ينتهي ورد المراجعة البعيدة كل يوم.';

  @override
  String get planBoundaryRow => 'أنهِ المقطع عند';

  @override
  String presetConfirmTitle(String name) {
    return 'التبديل إلى «$name»؟';
  }

  @override
  String get presetConfirmBody =>
      'تُستبدل قواعد المراجعة ومقدار الحفظ بما في القالب. أيام الراحة تبقى، وسجلّك لا يتغير. ترى المعاينة قبل الحفظ.';

  @override
  String get presetConfirmAction => 'استبدال';

  @override
  String get presetSheetSubtitle => 'اختر قالبًا لتبدأ منه من جديد.';

  @override
  String get planRestAddTitle => 'أيام الراحة الأسبوعية';

  @override
  String get planRestAddSubtitle => 'اختر أيامًا تتكرر كل أسبوع.';

  @override
  String get ruleAdd => 'إضافة قاعدة';

  @override
  String get restScopeAll => 'كل شيء';

  @override
  String get restScopeNewOnly => 'الحفظ فقط';

  @override
  String get restRemove => 'إزالة يوم الراحة';

  @override
  String get restAdd => 'إضافة يوم راحة';

  @override
  String get restAddWeekly => 'إضافة راحة أسبوعية';

  @override
  String get planRestDateTitle => 'يوم راحة';

  @override
  String get planRestDateSubtitle => 'ليوم واحد لا يتكرر.';

  @override
  String get planRestDateLabel => 'التاريخ';

  @override
  String get planRestDateScope => 'ما يتوقف في هذا اليوم';

  @override
  String get planRestDateAdd => 'إضافة';

  @override
  String planBasedOn(String name) {
    return 'مبنية على «$name»';
  }

  @override
  String get planSummaryTitle => 'خطتك باختصار';

  @override
  String get planPresets => 'القوالب';

  @override
  String get planRulesTitle => 'قواعد المراجعة';

  @override
  String get planRulesSubtitle => 'كل قاعدة تحدد ماذا تراجع، ومتى، وكم.';

  @override
  String get planRulesInfo =>
      'القريبة لما حفظته حديثًا حتى يثبت. والبعيدة تدور على ما ثبت، فتمر عليه كله في المدة التي تختارها. ينتقل المحفوظ من القريبة إلى البعيدة تلقائيًا.';

  @override
  String planPreviewTitle(String days) {
    return 'معاينة $days يومًا';
  }

  @override
  String get planPreviewSubtitle =>
      'حجم الورد المتوقع لكل يوم بحسب قواعدك. الأيام الفارغة أيام راحة أو بلا مهام.';

  @override
  String get planMissedTitle => 'إذا فاتتك مراجعة';

  @override
  String get planMissedSubtitle =>
      'للمراجعة البعيدة فقط. الحفظ الجديد يكمل دائمًا من حيث توقفت.';

  @override
  String get planMissedInfo =>
      'المراجعة القريبة تتبع آخر ما حفظته، فلا يتراكم منها شيء. وما فاتك منها يبقى «قيد التثبيت» في الخريطة حتى تراجعه.';

  @override
  String get planRestSubtitle =>
      'لكل يوم راحة أن يوقف كل شيء، أو الحفظ الجديد فقط.';

  @override
  String get planUnsaved =>
      'تغييرات غير محفوظة. تسري من اليوم، وسجلّك السابق لا يتغير.';

  @override
  String get planSaved => 'حُفظت الخطة.';

  @override
  String get planSave => 'حفظ التغييرات';

  @override
  String get planDiscard => 'تجاهل';

  @override
  String get planPickPreset => 'اختر قالبًا';

  @override
  String get ruleNewTitle => 'قاعدة جديدة';

  @override
  String get ruleEditTitle => 'قاعدة مراجعة';

  @override
  String get ruleStepWhat => 'أولًا: ماذا تراجع؟';

  @override
  String get ruleStepWhatInfo =>
      '«أيام حفظت فيها» تتجاهل أيام الراحة والانقطاع، فتبقى المراجعة على آخر ما حفظته مهما طال الغياب. «أيام من التقويم» تعدّ كل يوم، فإن غبت أسبوعًا لم يبقَ فيها شيء.';

  @override
  String get ruleStepWhen => 'ثانيًا: متى؟';

  @override
  String get ruleStepHowMuch => 'ثالثًا: كم؟';

  @override
  String get ruleStepHowMuchInfo =>
      '«مدة الدورة»: تحدد عدد الأيام ونحسب المقدار اليومي. «مقدار يومي»: تحدد الصفحات ونحسب طول الدورة.';

  @override
  String get ruleIncomplete => 'أكمل الاختيار لحفظ القاعدة.';

  @override
  String get ruleSave => 'حفظ القاعدة';

  @override
  String get ruleDelete => 'حذف';

  @override
  String ruleRotationSentence(String pool, String sizing) {
    return 'راجع $pool بالتناوب، $sizing';
  }

  @override
  String get ruleSizingEmpty =>
      'لا محفوظ في هذه المجموعة بعد، فلا مهام لها حتى تحفظ أو تحدد ما تحفظه.';

  @override
  String ruleSizingPerDay(String perDay, String pool) {
    return 'نحو $perDay في كل يوم مراجعة، من $pool في المجموعة.';
  }

  @override
  String ruleSizingCycle(int count, String pool, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نحو دورة كاملة كل $n يومًا، من $pool في المجموعة.',
      few: 'نحو دورة كاملة كل $n أيام، من $pool في المجموعة.',
      two: 'نحو دورة كاملة كل يومين، من $pool في المجموعة.',
      one: 'دورة كاملة كل يوم، من $pool في المجموعة.',
    );
    return '$_temp0';
  }

  @override
  String get ruleSizingByCycle => 'مدة الدورة';

  @override
  String get ruleSizingByAmount => 'مقدار يومي';

  @override
  String get ruleCycleDays => 'أيام الدورة';

  @override
  String get rulePagesPerDay => 'صفحات يوميًا';

  @override
  String get selMemDays => 'آخر … أيام حفظت فيها';

  @override
  String get selMemDaysHint =>
      'تُعدّ أيام الحفظ فقط. أيام الراحة والانقطاع لا تُحسب.';

  @override
  String get selCalDays => 'آخر … أيام من التقويم';

  @override
  String get selCalDaysHint => 'تُعدّ كل الأيام، حفظت فيها أم لم تحفظ.';

  @override
  String get selLastPages => 'آخر … صفحات حفظتها';

  @override
  String get selLastPagesHint => 'بالمقدار لا بالأيام.';

  @override
  String get selEstablishedHint => 'ما تجاوز المراجعة القريبة وثبت.';

  @override
  String get selAllHint => 'القديم والجديد معًا.';

  @override
  String get selFixedRange => 'مقطع محدد';

  @override
  String get selFixedRangeHint => 'سور أو أجزاء تختارها.';

  @override
  String get selFixedRangeAdd => 'إضافة مقطع';

  @override
  String get selCount => 'العدد';

  @override
  String get cadenceWeekdays => 'أيام الأسبوع';

  @override
  String get cadenceMonthDays => 'أيام الشهر';

  @override
  String get cadenceMonthDaysNone => 'اختر أيامًا من الشهر';

  @override
  String get cadenceMonthDaysTitle => 'أيام من الشهر';

  @override
  String get cadenceMonthDaysSubtitle =>
      'اليوم الذي لا يحتويه شهر ما لا يُحسب فيه.';

  @override
  String get calendarHijriName => 'هجري';

  @override
  String get calendarGregorianName => 'ميلادي';

  @override
  String get settingsDisplay => 'العرض';

  @override
  String get settingsDigits => 'الأرقام';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsDate => 'التاريخ';

  @override
  String get settingsCalendar => 'التقويم';

  @override
  String get calendarBoth => 'كلاهما';

  @override
  String get settingsPrimaryCalendar => 'التاريخ الأبرز';

  @override
  String get settingsPrimaryCalendarHint => 'يظهر بخط أكبر، والآخر تحته';

  @override
  String get calendarHijriDefinite => 'الهجري';

  @override
  String get calendarGregorianDefinite => 'الميلادي';

  @override
  String get settingsHijriOffset => 'ضبط التاريخ الهجري';

  @override
  String get settingsHijriOffsetHint => 'إن اختلف عن رؤية الهلال في بلدك';

  @override
  String hijriOffsetValue(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم',
    );
    return '$_temp0';
  }

  @override
  String get settingsHijriOffsetSheet =>
      'قدّم التاريخ الهجري أو أخّره حتى يوافق بداية الشهر في بلدك.';

  @override
  String get hijriOffsetDays => 'الأيام';

  @override
  String hijriOffsetPreview(String date) {
    return 'اليوم: $date';
  }

  @override
  String get settingsWeekStart => 'بداية الأسبوع';

  @override
  String get settingsMemorization => 'الحفظ والمراجعة';

  @override
  String get settingsMushaf => 'المصحف';

  @override
  String get settingsMushafHint => 'المصحف الوحيد المتاح حاليًا';

  @override
  String mushafMadani(String pages) {
    return 'المدينة ($pages صفحة)';
  }

  @override
  String get settingsEstimateHint => 'يظهر في الإحصاءات';

  @override
  String get settingsReminderNote =>
      'تذكير واحد في اليوم كحد أقصى. لا يصل في أيام الراحة ولا بعد إتمام ورد اليوم.';

  @override
  String get dataTitle => 'بياناتك';

  @override
  String get exportJson => 'تصدير إلى ملف JSON';

  @override
  String get importJson => 'استيراد من ملف JSON';

  @override
  String get importJsonHint => 'يستبدل كل بياناتك الحالية';

  @override
  String get dataNote =>
      'بياناتك على هذا الجهاز، وفي النسخ الاحتياطي لهاتفك إن كنت فعّلته. لا حساب، ولا خوادم.';

  @override
  String get exportDone => 'حُفظ الملف.';

  @override
  String get exportFailed => 'تعذّر حفظ الملف.';

  @override
  String get importReadFailed => 'تعذّرت قراءة الملف.';

  @override
  String get importDone => 'استُوردت البيانات.';

  @override
  String get importErrorTitle => 'لا يمكن استيراد هذا الملف';

  @override
  String get importErrorNotJson =>
      'الملف ليس بصيغة JSON. اختر ملفًا صدّرته من راسخ.';

  @override
  String get importErrorNotRasikh => 'هذا الملف ليس نسخة من بيانات راسخ.';

  @override
  String get importErrorVersion =>
      'صُدّر هذا الملف من إصدار أحدث من راسخ. حدّث التطبيق ثم أعد المحاولة.';

  @override
  String get importErrorInvalid =>
      'الملف من راسخ لكن بعض محتواه غير صالح، فلم يُستورد شيء.';

  @override
  String get importConfirmTitle => 'استبدال كل بياناتك؟';

  @override
  String importConfirmBody(String date, String events, String plans) {
    return 'نسخة من $date فيها $events و$plans. ستحلّ محل خطتك وسجلّك وإعداداتك الحالية، ولا يمكن التراجع.';
  }

  @override
  String entryCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n سجل',
      many: '$n سجلًا',
      few: '$n سجلات',
      two: 'سجلّان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return '$_temp0';
  }

  @override
  String planCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n خطة',
      many: '$n خطة',
      few: '$n خطط',
      two: 'خطتان',
      one: 'خطة واحدة',
      zero: 'لا خطط',
    );
    return '$_temp0';
  }

  @override
  String get importConfirmAction => 'استبدال واستيراد';

  @override
  String get historyTitle => 'السجل';

  @override
  String get historyAll => 'الكل';

  @override
  String get historyOther => 'أخرى';

  @override
  String get historyEmpty => 'لا سجلات هنا بعد.';

  @override
  String get entryEditDate => 'تغيير التاريخ';

  @override
  String get aboutTitle => 'عن راسخ';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutLicenseTitle => 'الترخيص';

  @override
  String get aboutLicense => 'برنامج حر ومفتوح المصدر';

  @override
  String get aboutLicenseHint =>
      'رخصة GPL-3.0 أو أحدث. لك أن تستخدمه وتدرسه وتعدّله وتشاركه.';

  @override
  String get aboutSource => 'الشيفرة المصدرية';

  @override
  String get aboutCopyLink => 'نسخ الرابط';

  @override
  String get aboutLinkCopied => 'نُسخ الرابط.';

  @override
  String get aboutCredits => 'شكر وتقدير';

  @override
  String get aboutCreditQuran => 'بيانات المصحف';

  @override
  String get aboutCreditQuranHint =>
      'حدود الصفحات والأجزاء والأحزاب وأسماء السور من مشروع quran_android (رخصة GPL-3.0).';

  @override
  String get aboutCreditFonts => 'الخطوط';

  @override
  String get aboutCreditFontsHint =>
      'Noto Sans Arabic وNoto Kufi Arabic وAmiri وInter، برخصة SIL Open Font License 1.1.';

  @override
  String get aboutCreditSqlite => 'SQLite';

  @override
  String get aboutCreditSqliteHint => 'قاعدة البيانات، وهي ملك عام.';

  @override
  String get aboutPackages => 'تراخيص المكتبات';

  @override
  String get aboutLegalese => '© 2026 Itqan Applications\nرخصة GPL-3.0 أو أحدث';

  @override
  String get aboutDeveloper => 'من Itqan Applications';

  @override
  String get aboutPrivacy =>
      'يعمل راسخ دون إنترنت، بلا حساب ولا تتبّع. لا يُرسل شيئًا إلا رسائل الإبلاغ التي ترسلها بنفسك.';

  @override
  String get reminderTitle => 'ورد اليوم';

  @override
  String reminderNew(String range) {
    return 'حفظ: $range';
  }

  @override
  String reminderRevise(String ranges) {
    return 'مراجعة: $ranges';
  }

  @override
  String reminderNewAndRevisions(String range, int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText مراجعة',
      many: '$countText مراجعة',
      few: '$countText مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة',
    );
    return 'حفظ: $range، و$_temp0';
  }

  @override
  String get reminderChannelDescription =>
      'تذكير واحد في اليوم بورد الحفظ والمراجعة.';

  @override
  String get notifyPermissionWhy =>
      'سيطلب الجهاز إذنًا لعرض الإشعارات، ولا يُستخدم إلا لهذا التذكير.';

  @override
  String get notifyPermissionDenied =>
      'لم يُسمح بالإشعارات، فبقي التذكير متوقفًا. يمكنك السماح بها لاحقًا من إعدادات الجهاز.';

  @override
  String get notifyBlocked =>
      'الإشعارات متوقفة لراسخ في إعدادات الجهاز، فلن يصل التذكير.';

  @override
  String get feedbackTitle => 'الإبلاغ عن مشكلة أو اقتراح';

  @override
  String get feedbackIntro =>
      'تصل رسالتك إلى المطوّر. لا يُرسل شيء إلا حين تضغط «إرسال».';

  @override
  String get feedbackKind => 'النوع';

  @override
  String get feedbackKindBug => 'مشكلة';

  @override
  String get feedbackKindSuggestion => 'اقتراح';

  @override
  String get feedbackKindOther => 'أخرى';

  @override
  String get feedbackMessage => 'رسالتك';

  @override
  String get feedbackMessageHint => 'ماذا حدث؟ وماذا كنت تتوقع؟';

  @override
  String get feedbackEmail => 'بريدك للرد (اختياري)';

  @override
  String get feedbackEmailInvalid => 'تحقّق من عنوان البريد';

  @override
  String get feedbackIncludeLog => 'إرفاق سجل الأخطاء';

  @override
  String get feedbackIncludeLogHint => 'يساعدنا على معرفة سبب المشكلة';

  @override
  String get feedbackLogHint =>
      'السجل تفاصيل تقنية فقط: نص الخطأ وموضعه وإصدار التطبيق والنظام. لا يحتوي خطتك ولا سجل وردك.';

  @override
  String get feedbackPreview => 'عرض ما سيُرسل';

  @override
  String feedbackPending(String countText) {
    return 'رسائل بانتظار الإرسال: $countText';
  }

  @override
  String get feedbackSend => 'إرسال';

  @override
  String get feedbackSent => 'وصلت رسالتك، شكرًا لك.';

  @override
  String get feedbackQueued => 'حُفظت رسالتك، وستُرسل حين يتوفّر الاتصال.';

  @override
  String get feedbackRateLimited =>
      'أرسلت عدة رسائل في الساعة الأخيرة. حاول مرة أخرى بعد قليل.';

  @override
  String get aboutCreditReports => 'رسائل الإبلاغ';

  @override
  String get aboutCreditReportsHint =>
      'تُستقبل عبر GlitchTip، وهي خدمة مفتوحة المصدر.';

  @override
  String get aboutPrivacyBeta =>
      'هذه نسخة تجريبية تبحث عن التحديثات عبر Firebase App Distribution.';

  @override
  String get updatesTitle => 'التحديثات';

  @override
  String get updatesPrompts => 'التنبيه بالتحديثات';

  @override
  String get updatesCheckNow => 'البحث عن تحديث الآن';

  @override
  String updatesLastCheck(String date) {
    return 'آخر بحث: $date';
  }

  @override
  String updatesSkipped(String version) {
    return 'الإصدار المتجاوز: $version';
  }

  @override
  String get updatesShowSkipped => 'إظهاره مجددًا';

  @override
  String get updatesNote =>
      'نسخة تجريبية: تصل التحديثات عبر Firebase App Distribution، ويلزم تسجيل الدخول بحساب المختبِر مرة واحدة.';

  @override
  String get updatesUpToDate => 'لديك أحدث إصدار.';

  @override
  String get updatesCheckFailed => 'تعذّر البحث عن تحديث الآن. حاول لاحقًا.';

  @override
  String get updatesSignInNeeded =>
      'سجّل الدخول بحساب المختبِر لتصلك التحديثات.';

  @override
  String get updatesUnavailable => 'التحديثات غير متاحة في هذه النسخة.';

  @override
  String get updatesChecking => 'جارٍ البحث…';

  @override
  String get updateSheetTitle => 'إصدار جديد متاح';

  @override
  String get updateSheetNotes => 'ما الجديد';

  @override
  String get updateNow => 'التحديث الآن';

  @override
  String get updateLater => 'ذكّرني لاحقًا';

  @override
  String get updateSkip => 'تخطّي هذا الإصدار';

  @override
  String get updateNever => 'لا تسألني مجددًا';

  @override
  String get updateNeverDone =>
      'أُوقف التنبيه بالتحديثات. يمكنك تشغيله من الإعدادات.';

  @override
  String get updateStarting => 'جارٍ تنزيل التحديث…';

  @override
  String get updateStartFailed =>
      'تعذّر التحديث الآن. يمكنك تثبيته من رسالة دعوة المختبِرين أو من تطبيق App Tester.';

  @override
  String get updateDownloadFailed =>
      'تعذّر تنزيل التحديث. تحقّق من الاتصال وحاول مجددًا.';

  @override
  String get updateInstallFailed =>
      'تعذّر تثبيت التحديث. يمكنك تثبيته من رسالة دعوة المختبِرين أو من تطبيق App Tester.';

  @override
  String get updateCancelled =>
      'أُلغي التحديث. يمكنك المحاولة مجددًا في أي وقت.';

  @override
  String get onboardingSaveFailed => 'تعذّر حفظ الإعداد. حاول مرة أخرى.';

  @override
  String get notifyScheduleFailed =>
      'تعذّر ضبط التذكير على هذا الجهاز. جرّب إرسال إشعار تجريبي، أو افتح إعدادات الإشعارات.';

  @override
  String get notifyTest => 'إرسال إشعار تجريبي';

  @override
  String get notifyTestHint => 'يظهر إشعار الآن، وآخر بعد دقيقة تقريبًا';

  @override
  String get notifyTestTitle => 'راسخ: إشعار تجريبي';

  @override
  String get notifyTestBody => 'هكذا يصلك التذكير اليومي.';

  @override
  String get notifyTestLaterBody =>
      'وصل الإشعار المجدول أيضًا، فالتذكير يعمل على جهازك.';

  @override
  String get notifyTestSent =>
      'أُرسل إشعار تجريبي. إن لم يصل الثاني خلال دقائق، فانظر «لا يصل التذكير؟».';

  @override
  String get notifyTestFailed => 'تعذّر إرسال الإشعار التجريبي.';

  @override
  String get notifyOpenSettings => 'إعدادات الإشعارات';

  @override
  String get notifyOpenAppSettings => 'إعدادات التطبيق';

  @override
  String get notifyBackgroundRestricted =>
      'النظام يقيّد عمل راسخ في الخلفية، فقد لا يصل التذكير.';

  @override
  String get notifyHelpTitle => 'لا يصل التذكير؟';

  @override
  String get notifyHelpBody =>
      'بعض الأجهزة توقف التطبيقات لتوفير البطارية، فيتأخر التذكير أو لا يصل. افتح إعدادات التطبيق، ثم البطارية، واسمح لراسخ بالعمل في الخلفية (في بعض الأجهزة: «تشغيل التطبيق» ثم «إدارة يدوية»). وتأكد في إعدادات الإشعارات أن إشعارات راسخ مفعّلة. فتح راسخ يعيد ضبط التذكيرات دائمًا.';

  @override
  String get importSelectGroup => 'تحديد الكل';

  @override
  String get importClearGroup => 'إلغاء التحديد';

  @override
  String get importNoMatch => 'لا سورة بهذا الاسم أو الرقم';

  @override
  String juzCellStart(String n, String name) {
    return 'الجزء $n، يبدأ بسورة $name';
  }

  @override
  String get strengthSubtitle =>
      'اختر لكل جزء أو سورة: متقن أم يحتاج مراجعة. ما يحتاج مراجعة يأتي أولًا في المراجعة.';

  @override
  String get strengthAll => 'للكل مرة واحدة';

  @override
  String get strengthEach => 'أو لكل جزء على حدة';

  @override
  String strengthSummary(String solid, String weak) {
    return 'متقن: $solid، يحتاج مراجعة: $weak';
  }

  @override
  String get recommendedTitle => 'خطة مقترحة لك';

  @override
  String get recommendedSubtitle => 'بنيناها من إجاباتك لتبدأ مباشرة.';

  @override
  String get recommendedLater => 'يمكنك تعديل الخطة في أي وقت من «الخطة».';

  @override
  String get recommendedUse => 'اعتماد هذه الخطة';

  @override
  String get recommendedPersonalize => 'تخصيص';

  @override
  String get planJuzPerDay => 'جزء كل يوم';

  @override
  String get recommendedWhyStarter =>
      'لأنك تحفظ جديدًا: حفظ يومي، ومراجعة قريبة لما حفظته حديثًا، ومراجعة بعيدة للباقي.';

  @override
  String get recommendedWhyWeekly =>
      'لأنك تراجع فقط وما تحفظه ليس كثيرًا: تمرّ عليه كله كل أسبوع.';

  @override
  String get recommendedWhyJuz =>
      'لأنك تراجع فقط: جزء كل يوم، فتمرّ على كل ما تحفظه في أيام بعدد أجزائه.';

  @override
  String get recommendedWhyMonthly =>
      'لأنك تحفظ القرآن أو أكثره: ختمة كل شهر، نحو جزء في اليوم.';

  @override
  String get recommendedWhyNothing =>
      'لم تحدّد ما تحفظه بعد. تظهر المراجعة حين تضيفه من «التقدّم».';

  @override
  String tourStepOf(String n, String total) {
    return '$n من $total';
  }

  @override
  String get tourSkip => 'تخطَّ الجولة';

  @override
  String get tourNext => 'التالي';

  @override
  String get tourDone => 'فهمت';

  @override
  String get tourTaskTitle => 'ورد اليوم';

  @override
  String get tourTaskBody =>
      'يقترح راسخ كل يوم ما تحفظه وما تراجعه. «تم» يسجّل ما أنجزته، و«تعديل» يغيّر المقطع إن قرأت غيره، و«ليس اليوم» يؤجّله دون حرج.';

  @override
  String get tourDaysTitle => 'شريط الأيام';

  @override
  String get tourDaysBody =>
      'الأيام الماضية تُظهر ما أنجزته، والقادمة ما هو مخطّط. اضغط يومًا لتراه أو تعدّله، أو لتجعله يوم راحة.';

  @override
  String get tourProgressBody =>
      'خريطة حفظك بالسور والأجزاء والأحزاب، وإحصاءاتك.';

  @override
  String get tourPlanBody =>
      'خطتك بكلمات واضحة. من هنا تغيّر مقدار الحفظ وقواعد المراجعة وأيام الراحة.';

  @override
  String get tourMoreBody =>
      'السجل والإعدادات والتذكير والنسخ الاحتياطي. ومن هنا تعيد هذه الجولة متى شئت.';

  @override
  String get tourReplay => 'إعادة جولة التعريف';

  @override
  String get importWholeTitle => 'أحفظ القرآن كاملًا';

  @override
  String get importWholeHint =>
      'تُحدَّد الأجزاء كلها دفعة واحدة، ويمكنك بعدها إلغاء ما شئت.';

  @override
  String get importWholeQuran => 'القرآن كاملًا';

  @override
  String get recommendedWhyHafiz =>
      'لأنك تحفظ القرآن كاملًا: ختمة كل شهر، نحو جزء في اليوم.';

  @override
  String get planWholeMemorized => 'أتممت حفظ القرآن، فخطتك الآن للمراجعة.';

  @override
  String get planNewTurnOff => 'إيقاف الحفظ الجديد';

  @override
  String get summaryEmptyRevision => 'لا قواعد بعد. أضف قاعدة مراجعة.';

  @override
  String get widgetLeftToday => 'متبقٍ اليوم';

  @override
  String widgetOfTotal(String total) {
    return 'من $total';
  }

  @override
  String widgetCount(String done, String total) {
    return '$done من $total';
  }

  @override
  String widgetMoreTasks(String count) {
    return 'و$count أخرى';
  }

  @override
  String get widgetStale => 'افتح التطبيق لعرض ورد اليوم.';

  @override
  String get widgetTomorrow => 'غدًا';

  @override
  String get widgetTodayShort => 'ورد اليوم';

  @override
  String get widgetProgressTitle => 'التقدّم';

  @override
  String widgetProgressPages(String memorized, String total) {
    return '$memorized من $total';
  }

  @override
  String get widgetProgressShareMemorized => 'من المصحف محفوظ';

  @override
  String widgetProgressChart(String states) {
    return 'حال المحفوظ: $states';
  }

  @override
  String get widgetListSeparator => '، ';

  @override
  String get widgetProgressNothing => 'لا محفوظ بعد';

  @override
  String get widgetProgressEmpty =>
      'لم تحدّد ما تحفظه بعد. حدّده مرة واحدة ليظهر تقدّمك هنا.';

  @override
  String get widgetProgressEmptyShort =>
      'ليظهر تقدّمك هنا، حدّد ما تحفظه من المصحف.';

  @override
  String get widgetProgressAction => 'حدّد ما تحفظه';
}
