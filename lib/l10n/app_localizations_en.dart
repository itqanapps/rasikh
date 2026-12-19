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
      one: '$countText more range',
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
      one: '$text page',
    );
    return '$_temp0';
  }

  @override
  String ayahCount(int count, String text) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$text ayahs',
      one: '$text ayah',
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

  @override
  String get trackNew => 'New memorization';

  @override
  String get trackNear => 'Near revision';

  @override
  String get trackFar => 'Far revision';

  @override
  String get trackNameNew => 'new memorization';

  @override
  String get trackNameNear => 'near revision';

  @override
  String get trackNameFar => 'far revision';

  @override
  String get eventImported => 'Memorized before';

  @override
  String get eventUnmarked => 'Unmarked';

  @override
  String eventSkipped(String track) {
    return 'Not today: $track';
  }

  @override
  String get todayOptions => 'Day options';

  @override
  String get menuRestFull => 'Full rest today';

  @override
  String get menuRestFullHint => 'No memorization, no revision';

  @override
  String get menuRestNoNew => 'No new memorization today';

  @override
  String get menuRestNoNewHint => 'Revision continues';

  @override
  String get menuRestUndo => 'Cancel rest';

  @override
  String get menuLog => 'Log memorization or revision';

  @override
  String get todayWird => 'Today\'s portion';

  @override
  String todayRemaining(String left, String total) {
    return '$left of $total left';
  }

  @override
  String get todayAllDoneShort => 'All done';

  @override
  String get todayAllDone =>
      'Today\'s portion is complete. May Allah bless you.';

  @override
  String get todayNothingPlanned => 'Nothing is planned for today.';

  @override
  String get todayNothingPlannedHint =>
      'Mark what you know in Progress, or turn on new memorization in Plan.';

  @override
  String get todayNoPlan => 'No plan yet';

  @override
  String get todayNoPlanBody =>
      'Set up a simple plan in a minute; you can change it any time.';

  @override
  String get todaySetUpPlan => 'Set up a plan';

  @override
  String get restDayTitle => 'Rest day';

  @override
  String get restDayBody =>
      'No tasks today. The plan will wait for you; we continue when you are back.';

  @override
  String get restNoNewBanner =>
      'No new memorization today; revision continues.';

  @override
  String get undo => 'Undo';

  @override
  String get taskDone => 'Done';

  @override
  String get taskAdjust => 'Adjust';

  @override
  String get taskNotToday => 'Not today';

  @override
  String get taskWhyNew => 'Suggested';

  @override
  String taskWhyFar(String day, String length) {
    return 'Day $day of $length';
  }

  @override
  String taskWhyFarCycle(String cycle) {
    return 'Cycle $cycle';
  }

  @override
  String selectorMemDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'last $n memorization days',
      one: 'last memorization day',
    );
    return '$_temp0';
  }

  @override
  String selectorCalDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'last $n days',
      one: 'last day',
    );
    return '$_temp0';
  }

  @override
  String selectorLastPages(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'last $n pages',
      one: 'last page',
    );
    return '$_temp0';
  }

  @override
  String skippedLine(String track) {
    return '$track is put off until after today.';
  }

  @override
  String skipTitle(String track) {
    return 'Put off $track?';
  }

  @override
  String get skipBodyNew =>
      'That\'s fine. Tomorrow\'s suggestion starts where you stopped, and nothing piles up.';

  @override
  String get skipBodyNear =>
      'These ayahs stay \"consolidating\" on the map until you revise them once, then they move to far revision as usual.';

  @override
  String get skipBodyFarShift =>
      'Per your plan (shift): you continue tomorrow where you stopped, and the cycle ends one day later.';

  @override
  String get skipBodyFarSpread =>
      'Per your plan (spread): you continue tomorrow where you stopped, and the rest is spread over the remaining days of the cycle.';

  @override
  String get skipBodyFarSkip =>
      'Per your plan (skip): today\'s portion is left for the next cycle, and tomorrow continues from tomorrow\'s place.';

  @override
  String get skipConfirm => 'Yes, not today';

  @override
  String get adjustTitleNew => 'What did you memorize?';

  @override
  String get adjustTitleRevision => 'What did you revise?';

  @override
  String adjustSuggested(String range) {
    return 'The suggestion was $range. Record what you did, less or more.';
  }

  @override
  String get dayDone => 'What was done';

  @override
  String get dayPlanned => 'Planned, may change';

  @override
  String get dayEmpty => 'Nothing was recorded on this day.';

  @override
  String get dayNothingPlanned => 'Nothing is planned for this day.';

  @override
  String get dayNoPreview => 'No preview for this day yet.';

  @override
  String get dayMakeRest => 'Make it a rest day';

  @override
  String get dayCancelRest => 'Cancel rest day';

  @override
  String get dayRestFromPlan => 'A rest day in your plan.';

  @override
  String get dayAdd => 'Add';

  @override
  String get dayBackToToday => 'Back to today';

  @override
  String get entryEdit => 'Edit range';

  @override
  String get entryDelete => 'Delete';

  @override
  String get entryDeleted => 'Entry deleted.';

  @override
  String get entryMenu => 'Entry options';

  @override
  String get logTitle => 'Log progress';

  @override
  String get logMemorized => 'Memorized';

  @override
  String get logRevised => 'Revised';

  @override
  String get daysLabel => 'Days';

  @override
  String onboardingStep(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingFinish => 'Start';

  @override
  String get welcomeTagline =>
      'A calm companion for memorizing and revising the Quran. It suggests; you decide.';

  @override
  String get welcomeLanguage => 'Language';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeSkipSetup => 'Skip setup';

  @override
  String get welcomeHint =>
      'A few short questions to suggest a plan. Every step is optional and everything can be changed later.';

  @override
  String get importTitle => 'What have you memorized already?';

  @override
  String get importSubtitle =>
      'Mark what you know now so it enters revision. No need to be exact; you can change it any time.';

  @override
  String get importByJuz => 'By juz';

  @override
  String get importBySurah => 'By surah';

  @override
  String get importCustom => 'Pick by pages or a custom range';

  @override
  String get importCustomTitle => 'A range you know';

  @override
  String get importStrengthTitle => 'How well do you know it?';

  @override
  String get importSolid => 'Solid';

  @override
  String get importSolidHint => 'Goes into far revision';

  @override
  String get importWeak => 'Needs revision';

  @override
  String get importWeakHint => 'Gets priority first';

  @override
  String get importNone => 'I haven\'t memorized anything yet';

  @override
  String get importNothing => 'Nothing selected yet';

  @override
  String importSelected(String parts) {
    return 'Selected: $parts';
  }

  @override
  String juzCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n juz',
    );
    return '$_temp0';
  }

  @override
  String surahCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n surahs',
      one: '$n surah',
    );
    return '$_temp0';
  }

  @override
  String rangeCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ranges',
      one: '$n range',
    );
    return '$_temp0';
  }

  @override
  String juzCell(String n) {
    return 'Juz $n';
  }

  @override
  String surahCell(String n, String name) {
    return 'Surah $n, $name';
  }

  @override
  String get removeRange => 'Remove';

  @override
  String get newTitle => 'Memorize new material?';

  @override
  String get newSubtitle =>
      'Each day we suggest an amount to memorize, and you confirm what you actually did.';

  @override
  String get newYes => 'Yes';

  @override
  String get newYesHint => 'I memorize a little every day';

  @override
  String get newNo => 'Not now';

  @override
  String get newNoHint => 'I only revise what I know';

  @override
  String get newUnitAyahs => 'Ayahs';

  @override
  String get newUnitPages => 'Pages';

  @override
  String get newAmount => 'Daily amount';

  @override
  String get newStart => 'First portion';

  @override
  String get newChangeStart => 'Change start';

  @override
  String get newStartTitle => 'Where do you start?';

  @override
  String get presetTitle => 'How would you like to revise?';

  @override
  String get presetSubtitle =>
      'Pick a starting point. Everything can be changed later in Plan.';

  @override
  String get presetStarter => 'Starter';

  @override
  String presetStarterDesc(String near, String week, String cycle) {
    return 'Daily revision of your last $near memorization days, Fridays for the last $week days, and everything else every $cycle days.';
  }

  @override
  String get presetSsm => 'Sabaq, sabqi, manzil';

  @override
  String presetSsmDesc(String pages, String amount) {
    return 'A new page a day, revision of your last $pages pages, and $amount pages a day of older material.';
  }

  @override
  String get presetWeekly => 'Weekly khatm';

  @override
  String presetWeeklyDesc(String days) {
    return 'For those who know it: revise everything memorized in $days days.';
  }

  @override
  String get presetMonthly => 'Monthly khatm';

  @override
  String presetMonthlyDesc(String days) {
    return 'For those who know it: revise everything memorized in $days days, about a juz a day.';
  }

  @override
  String get presetCustom => 'Custom';

  @override
  String get presetCustomDesc => 'Start from scratch and build your own rules.';

  @override
  String get presetCustomize => 'Customize';

  @override
  String get presetTypicalDay => 'A typical day';

  @override
  String get presetPreviewCustom => 'Per your rules';

  @override
  String get presetPreviewEmpty =>
      'No tasks yet. Mark what you know or turn on new memorization.';

  @override
  String get trackShortNew => 'New';

  @override
  String get trackShortNear => 'Near';

  @override
  String get trackShortFar => 'Far';

  @override
  String get restTitle => 'Rest days';

  @override
  String get restSubtitle =>
      'On rest days there is no memorization or revision. You can add more later in Plan.';

  @override
  String get notifyTitle => 'Daily reminder';

  @override
  String get notifySubtitle =>
      'One reminder a day at the time you choose, none on rest days or once the day is done.';

  @override
  String get notifyEnabled => 'Remind me every day';

  @override
  String get notifyTime => 'Time';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get stateNotStarted => 'Not started';

  @override
  String get statePartial => 'Partial';

  @override
  String get stateConsolidating => 'Consolidating';

  @override
  String get stateEstablished => 'Established';

  @override
  String get stateDue => 'Needs revision';

  @override
  String get mapBySurah => 'Surah';

  @override
  String get mapByJuz => 'Juz';

  @override
  String get mapByHizb => 'Hizb';

  @override
  String surahUnit(String name) {
    return 'Surah $name';
  }

  @override
  String hizbCell(String n) {
    return 'Hizb $n';
  }

  @override
  String mapCellLabel(String name, String state) {
    return '$name, $state';
  }

  @override
  String summaryJuz(String percent) {
    return 'juz memorized ($percent%)';
  }

  @override
  String get summaryConsolidating => 'pages consolidating';

  @override
  String get summaryDue => 'pages need revision';

  @override
  String get statsDetailed => 'Detailed stats';

  @override
  String get unitMemorizedPart => 'Memorized part';

  @override
  String get unitMemorizedOn => 'Memorized';

  @override
  String get unitLastRevised => 'Last revised';

  @override
  String get unitNextPlanned => 'Next planned';

  @override
  String get unitNotYet => 'Not yet';

  @override
  String unitNotPlanned(String days) {
    return 'Not in the next $days days';
  }

  @override
  String get relToday => 'today';

  @override
  String get relYesterday => 'yesterday';

  @override
  String get relTomorrow => 'tomorrow';

  @override
  String relDaysAgo(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days ago',
      one: '$n day ago',
    );
    return '$_temp0';
  }

  @override
  String relInDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $n days',
      one: 'in $n day',
    );
    return '$_temp0';
  }

  @override
  String dateWithRelative(String date, String relative) {
    return '$date ($relative)';
  }

  @override
  String get unitMarkRevised => 'Revised today';

  @override
  String get unitMarkMemorized => 'Mark as memorized';

  @override
  String get unitMarkNotMemorized => 'Not memorized';

  @override
  String get unitRevisedDone => 'Revision recorded.';

  @override
  String get unitMemorizedDone => 'Added to memorized.';

  @override
  String get unitUnmarkedDone => 'Removed from memorized.';

  @override
  String get statsTitle => 'Stats';

  @override
  String get statsTotalTitle => 'Memorized';

  @override
  String get statsTotalSubtitle =>
      'Everything you memorized or marked as known.';

  @override
  String statsAyahs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ayahs',
      one: 'ayah',
    );
    return '$_temp0';
  }

  @override
  String statsPages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    return '$_temp0';
  }

  @override
  String get statsShare => 'of the mushaf';

  @override
  String get statsJuz => 'juz, about';

  @override
  String percent(String value) {
    return '$value%';
  }

  @override
  String get statsActivityTitle => 'Recent weeks';

  @override
  String get statsActivitySubtitle => 'Pages memorized and revised each week.';

  @override
  String statsThisWeek(String pages) {
    return 'This week: $pages';
  }

  @override
  String get statsThisWeekNone => 'Nothing recorded this week yet.';

  @override
  String statsWeekLabel(String date, String memorized, String revised) {
    return 'Week of $date: memorized $memorized, revised $revised';
  }

  @override
  String get statsRevision => 'Revision';

  @override
  String get statsStatesTitle => 'State of your memorization';

  @override
  String get statsStatesSubtitle => 'In pages, out of the whole mushaf.';

  @override
  String get statsStatesInfo =>
      '\"Consolidating\": memorized recently, still in near revision. \"Established\": settled and revised on time. \"Needs revision\": longer than its cycle since it was last revised.';

  @override
  String get statsEstimateTitle => 'Estimated completion';

  @override
  String get statsEstimateInfo =>
      'A rough estimate from the daily amount in your plan, skipping rest days. Not a deadline.';

  @override
  String statsEstimateDate(String date) {
    return 'At the current amount you would complete the mushaf around $date.';
  }

  @override
  String get statsEstimateOff =>
      'Turn on new memorization in your plan to see an estimate.';

  @override
  String get statsEstimateDone =>
      'You have memorized the whole mushaf. May Allah bless you.';

  @override
  String get statsEstimateFar =>
      'The current amount is too small for a meaningful estimate.';
}
