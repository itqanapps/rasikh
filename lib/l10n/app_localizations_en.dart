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
  String get eventRevisedFree => 'Free revision';

  @override
  String get eventImported => 'Memorized before';

  @override
  String get eventImportedWeak => 'Memorized before, needs revision';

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
  String restNextUp(String day) {
    return 'Next: $day';
  }

  @override
  String get restTomorrow => 'tomorrow';

  @override
  String get restRecordPrompt => 'Revised something today? Record it';

  @override
  String get restRecorded => 'Recorded today';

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
  String get stateEstablished => 'Rasikh';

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
  String mapShowOnly(String state) {
    return 'Show only $state';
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
  String get progressEmpty =>
      'Mark what you\'ve memorized to see your map here.';

  @override
  String get progressEmptyAction => 'Mark memorized';

  @override
  String get reminderWipedNote =>
      'Your phone may be stopping Rasikh\'s reminders.';

  @override
  String get reminderWipedAction => 'What can I do?';

  @override
  String get unitRevisedDone => 'Revision recorded.';

  @override
  String get unitMemorizedDone => 'Added to memorized.';

  @override
  String get unitUnmarkedDone => 'Removed from memorized.';

  @override
  String get unitMarkNeedsRevision => 'Needs revision';

  @override
  String get unitNeedsRevisionDone => 'Marked as needing revision.';

  @override
  String get unitHowKnownTitle => 'How well do you know it?';

  @override
  String get unitKnownNew => 'Just memorized';

  @override
  String get unitKnownNewHint => 'Stays in near revision until it settles.';

  @override
  String get unitKnownSolid => 'Rasikh';

  @override
  String get unitKnownSolidHint =>
      'You know it well, so it joins far revision.';

  @override
  String get unitKnownWeak => 'Needs revision';

  @override
  String get unitKnownWeakHint =>
      'Known, but shown as needing revision until you revise it.';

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
      '\"Consolidating\": memorized recently, still in near revision. \"Rasikh\": firmly rooted, solid in memory and revised on time. \"Needs revision\": longer than its cycle since it was last revised, or marked so by you.';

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

  @override
  String get statsEstimateHidden =>
      'Hidden for now. It gives a rough date for completing the mushaf based on your plan.';

  @override
  String get statsEstimateShow => 'Show estimate';

  @override
  String get statsEstimateConfirmTitle => 'Show the estimated date?';

  @override
  String statsEstimateConfirmBody(String more, String section) {
    return 'This date is only an estimate based on the daily amount in your current plan. It changes when the plan or your progress changes. It is not a deadline.\n\nYou can hide it any time from $more, under $section.';
  }

  @override
  String get statsEstimateConfirmAction => 'Show';

  @override
  String get listAndSeparator => ', ';

  @override
  String get listAndLast => ' and ';

  @override
  String get clauseJoin => ', and ';

  @override
  String get cadenceDaily => 'Every day';

  @override
  String everyWeekdays(String days) {
    return 'Every $days';
  }

  @override
  String weekdayIndefinite(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      '7': 'Sunday',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthDaysPhrase(String days, String calendar) {
    return 'On day $days of every $calendar month';
  }

  @override
  String get calendarHijri => 'Hijri';

  @override
  String get calendarGregorian => 'Gregorian';

  @override
  String get poolEstablished => 'All Rasikh material';

  @override
  String get poolAllMemorized => 'Everything you memorized';

  @override
  String get poolEstablishedObject => 'Rasikh material';

  @override
  String get poolAllObject => 'everything you memorized';

  @override
  String sizingCycle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'a cycle every $n days',
      one: 'a cycle every day',
    );
    return '$_temp0';
  }

  @override
  String sizingAmount(String pages) {
    return '$pages on each revision day';
  }

  @override
  String ruleNearSubtitle(String cadence) {
    return '$cadence, near revision';
  }

  @override
  String twoParts(String first, String second) {
    return '$first, $second';
  }

  @override
  String summaryReviseDays(String phrase) {
    return 'revise what you memorized in the $phrase';
  }

  @override
  String summaryRevisePages(String phrase) {
    return 'revise the $phrase you memorized';
  }

  @override
  String summaryMemorize(String amount) {
    return 'memorize about $amount';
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
  String get summaryPoolEstablished => 'Everything else';

  @override
  String get summaryPoolAll => 'Everything memorized';

  @override
  String summaryCycle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'once every $n days',
      one: 'every day',
    );
    return '$_temp0';
  }

  @override
  String summaryAmount(String pages) {
    return '$pages on each revision day';
  }

  @override
  String summaryAbout(String pages) {
    return 'about $pages a day';
  }

  @override
  String get summaryRest => 'rest';

  @override
  String get summaryRestNewOnly => 'no new memorization';

  @override
  String get summaryEmpty =>
      'No rules yet. Turn on new memorization or add a revision rule.';

  @override
  String dateSpan(String from, String to) {
    return '$from to $to';
  }

  @override
  String hijriDaySpan(String from, String to, String month) {
    return '$from to $to $month';
  }

  @override
  String get restWeekly => 'Weekly';

  @override
  String get restOnce => 'Once';

  @override
  String get restMonthly => 'Monthly';

  @override
  String get restYearly => 'Yearly';

  @override
  String get missedShift => 'Shift the schedule';

  @override
  String get missedShiftHint =>
      'Continue where you stopped; the cycle ends a little later.';

  @override
  String get missedSpread => 'Spread over the rest of the cycle';

  @override
  String get missedSpreadHint =>
      'The coming days get a little more so the cycle ends on time.';

  @override
  String get missedSkip => 'Skip';

  @override
  String get missedSkipHint =>
      'The missed part is left for this cycle, and you move on.';

  @override
  String get boundaryAyah => 'The exact amount';

  @override
  String get boundaryAyahHint => 'No rounding; a portion may end mid-page.';

  @override
  String get boundaryPage => 'End of a page';

  @override
  String get boundaryPageHint => 'The nearest page end.';

  @override
  String get boundaryRub => 'End of a quarter hizb';

  @override
  String get boundaryRubHint => 'The nearest end of a quarter hizb.';

  @override
  String get boundaryHizb => 'End of a hizb';

  @override
  String get boundaryHizbHint => 'The nearest hizb end, so amounts vary more.';

  @override
  String get boundarySurah => 'End of a surah';

  @override
  String get boundarySurahHint =>
      'The nearest surah end; long surahs split at a page end.';

  @override
  String previewDayEmpty(String date) {
    return '$date: nothing planned';
  }

  @override
  String previewDay(String date, String parts) {
    return '$date: $parts';
  }

  @override
  String get done => 'Done';

  @override
  String get planNewTitle => 'New memorization';

  @override
  String get planNewSubtitle =>
      'An approximate amount suggested each day. You then record what you actually memorized.';

  @override
  String get planNewEnabled => 'Suggest new memorization every day';

  @override
  String get planNewAmount => 'Suggested daily amount';

  @override
  String get planNewOff => 'Off';

  @override
  String get planBoundaryTitle => 'Where portions end';

  @override
  String get planBoundarySubtitle =>
      'Where each day\'s far revision portion ends.';

  @override
  String get planBoundaryRow => 'End portions at';

  @override
  String presetConfirmTitle(String name) {
    return 'Switch to \"$name\"?';
  }

  @override
  String get presetConfirmBody =>
      'Your revision rules and new memorization amount are replaced by the preset. Rest days stay, and your history does not change. You see a preview before saving.';

  @override
  String get presetConfirmAction => 'Replace';

  @override
  String get presetSheetSubtitle => 'Pick a preset to start over from.';

  @override
  String get planRestAddTitle => 'Weekly rest days';

  @override
  String get planRestAddSubtitle => 'Pick days that repeat every week.';

  @override
  String get ruleAdd => 'Add a rule';

  @override
  String get restScopeAll => 'Everything';

  @override
  String get restScopeNewOnly => 'New only';

  @override
  String get restRemove => 'Remove rest day';

  @override
  String get restAdd => 'Add a rest day';

  @override
  String get restAddWeekly => 'Add a weekly rest day';

  @override
  String get planRestDateTitle => 'Rest day';

  @override
  String get planRestDateSubtitle => 'For a single day; it does not repeat.';

  @override
  String get planRestDateLabel => 'Date';

  @override
  String get planRestDateScope => 'What pauses on this day';

  @override
  String get planRestDateAdd => 'Add';

  @override
  String planBasedOn(String name) {
    return 'Based on \"$name\"';
  }

  @override
  String get planSummaryTitle => 'Your plan at a glance';

  @override
  String get planPresets => 'Presets';

  @override
  String get planRulesTitle => 'Revision rules';

  @override
  String get planRulesSubtitle =>
      'Each rule sets what to revise, when, and how much.';

  @override
  String get planRulesInfo =>
      'Near revision is for what you memorized recently, until it settles. Far revision rotates over settled material, covering it all in the time you choose. Material moves from near to far automatically.';

  @override
  String planPreviewTitle(String days) {
    return '$days-day preview';
  }

  @override
  String get planPreviewSubtitle =>
      'The expected size of each day\'s portion under your rules. Empty days are rest days or have nothing planned.';

  @override
  String get planMissedTitle => 'If you miss a revision';

  @override
  String get planMissedSubtitle =>
      'For far revision only. New memorization always continues where you stopped.';

  @override
  String get planMissedInfo =>
      'Near revision follows what you memorized last, so nothing piles up. What you miss stays \"consolidating\" on the map until you revise it.';

  @override
  String get planRestSubtitle =>
      'Each rest day pauses everything, or only new memorization.';

  @override
  String get planUnsaved =>
      'Unsaved changes. They apply from today; your past history stays as it is.';

  @override
  String get planSaved => 'Plan saved.';

  @override
  String get planSave => 'Save changes';

  @override
  String get planDiscard => 'Discard';

  @override
  String get planPickPreset => 'Pick a preset';

  @override
  String get ruleNewTitle => 'New rule';

  @override
  String get ruleEditTitle => 'Revision rule';

  @override
  String get ruleStepWhat => 'First: what to revise?';

  @override
  String get ruleStepWhatInfo =>
      '\"Days you memorized on\" skips rest days and breaks, so revision stays on what you memorized last however long you were away. \"Calendar days\" counts every day, so after a week away nothing is left in it.';

  @override
  String get ruleStepWhen => 'Second: when?';

  @override
  String get ruleStepHowMuch => 'Third: how much?';

  @override
  String get ruleStepHowMuchInfo =>
      '\"Cycle length\": you set the days and we work out the daily amount. \"Daily amount\": you set the pages and we work out the cycle length.';

  @override
  String get ruleIncomplete => 'Complete your choices to save the rule.';

  @override
  String get ruleSave => 'Save rule';

  @override
  String get ruleDelete => 'Delete';

  @override
  String ruleRotationSentence(String pool, String sizing) {
    return 'revise $pool in rotation, $sizing';
  }

  @override
  String get ruleSizingEmpty =>
      'Nothing memorized in this group yet, so it has no tasks until you memorize or mark what you know.';

  @override
  String ruleSizingPerDay(String perDay, String pool) {
    return 'About $perDay on each revision day, out of $pool in the group.';
  }

  @override
  String ruleSizingCycle(int count, String pool, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A full cycle about every $n days, out of $pool in the group.',
      one: 'A full cycle every day, out of $pool in the group.',
    );
    return '$_temp0';
  }

  @override
  String get ruleSizingByCycle => 'Cycle length';

  @override
  String get ruleSizingByAmount => 'Daily amount';

  @override
  String get ruleCycleDays => 'Days per cycle';

  @override
  String get rulePagesPerDay => 'Pages a day';

  @override
  String get selMemDays => 'Last … days you memorized on';

  @override
  String get selMemDaysHint =>
      'Only days you memorized on count. Rest days and breaks do not.';

  @override
  String get selCalDays => 'Last … calendar days';

  @override
  String get selCalDaysHint =>
      'Every day counts, whether you memorized or not.';

  @override
  String get selLastPages => 'Last … pages you memorized';

  @override
  String get selLastPagesHint => 'By amount, not by days.';

  @override
  String get selEstablishedHint => 'What has left near revision and settled.';

  @override
  String get selAllHint => 'Old and new together.';

  @override
  String get selFixedRange => 'A specific part';

  @override
  String get selFixedRangeHint => 'Surahs or parts you choose.';

  @override
  String get selFixedRangeAdd => 'Add a range';

  @override
  String get selCount => 'Count';

  @override
  String get cadenceWeekdays => 'Weekdays';

  @override
  String get cadenceMonthDays => 'Month days';

  @override
  String get cadenceMonthDaysNone => 'Pick days of the month';

  @override
  String get cadenceMonthDaysTitle => 'Days of the month';

  @override
  String get cadenceMonthDaysSubtitle =>
      'A day a month does not have is skipped that month.';

  @override
  String get calendarHijriName => 'Hijri';

  @override
  String get calendarGregorianName => 'Gregorian';

  @override
  String get settingsDisplay => 'Display';

  @override
  String get settingsDigits => 'Digits';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDate => 'Date';

  @override
  String get settingsCalendar => 'Calendar';

  @override
  String get calendarBoth => 'Both';

  @override
  String get settingsPrimaryCalendar => 'Prominent date';

  @override
  String get settingsPrimaryCalendarHint => 'Shown larger, the other below it';

  @override
  String get calendarHijriDefinite => 'Hijri';

  @override
  String get calendarGregorianDefinite => 'Gregorian';

  @override
  String get settingsHijriOffset => 'Hijri date adjustment';

  @override
  String get settingsHijriOffsetHint =>
      'If it differs from the moon sighting where you live';

  @override
  String hijriOffsetValue(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0';
  }

  @override
  String get settingsHijriOffsetSheet =>
      'Move the Hijri date forward or back so months start as they do where you live.';

  @override
  String get hijriOffsetDays => 'Days';

  @override
  String hijriOffsetPreview(String date) {
    return 'Today: $date';
  }

  @override
  String get settingsWeekStart => 'Week starts on';

  @override
  String get settingsMemorization => 'Memorization and revision';

  @override
  String get settingsMushaf => 'Mushaf';

  @override
  String get settingsMushafHint => 'The only one available for now';

  @override
  String mushafMadani(String pages) {
    return 'Madani ($pages pages)';
  }

  @override
  String get settingsEstimateHint => 'Shown in the stats';

  @override
  String get settingsReminderNote =>
      'At most one reminder a day. None on rest days or once the day is done.';

  @override
  String get dataTitle => 'Your data';

  @override
  String get exportJson => 'Export to a JSON file';

  @override
  String get importJson => 'Import from a JSON file';

  @override
  String get importJsonHint => 'Replaces all your current data';

  @override
  String get dataNote =>
      'Your data stays on this device, and in your phone\'s own backup if you turned it on. No account, no servers.';

  @override
  String get exportDone => 'File saved.';

  @override
  String get exportFailed => 'Could not save the file.';

  @override
  String get importReadFailed => 'Could not read the file.';

  @override
  String get importDone => 'Data imported.';

  @override
  String get importErrorTitle => 'This file cannot be imported';

  @override
  String get importErrorNotJson =>
      'The file is not JSON. Pick a file exported from Rasikh.';

  @override
  String get importErrorNotRasikh => 'This file is not a Rasikh backup.';

  @override
  String get importErrorVersion =>
      'This file was exported by a newer version of Rasikh. Update the app and try again.';

  @override
  String get importErrorInvalid =>
      'The file is from Rasikh but some of its content is invalid, so nothing was imported.';

  @override
  String get importConfirmTitle => 'Replace all your data?';

  @override
  String importConfirmBody(String date, String events, String plans) {
    return 'A backup from $date with $events and $plans. It replaces your current plan, history and settings, and cannot be undone.';
  }

  @override
  String entryCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n entries',
      one: '$n entry',
      zero: 'no entries',
    );
    return '$_temp0';
  }

  @override
  String planCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n plans',
      one: '$n plan',
      zero: 'no plans',
    );
    return '$_temp0';
  }

  @override
  String get importConfirmAction => 'Replace and import';

  @override
  String get historyTitle => 'History';

  @override
  String get historyAll => 'All';

  @override
  String get historyOther => 'Other';

  @override
  String get historyEmpty => 'No entries here yet.';

  @override
  String get entryEditDate => 'Change date';

  @override
  String get aboutTitle => 'About Rasikh';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicenseTitle => 'License';

  @override
  String get aboutLicense => 'Free and open source software';

  @override
  String get aboutLicenseHint =>
      'GPL-3.0-or-later. You may use, study, change and share it.';

  @override
  String get aboutSource => 'Source code';

  @override
  String get aboutCopyLink => 'Copy link';

  @override
  String get aboutLinkCopied => 'Link copied.';

  @override
  String get aboutCredits => 'Credits';

  @override
  String get aboutCreditQuran => 'Mushaf data';

  @override
  String get aboutCreditQuranHint =>
      'Page, juz and hizb boundaries and surah names from the quran_android project (GPL-3.0).';

  @override
  String get aboutCreditFonts => 'Fonts';

  @override
  String get aboutCreditFontsHint =>
      'Noto Sans Arabic, Noto Kufi Arabic, Amiri and Inter, under the SIL Open Font License 1.1.';

  @override
  String get aboutCreditSqlite => 'SQLite';

  @override
  String get aboutCreditSqliteHint =>
      'The database engine, in the public domain.';

  @override
  String get aboutPackages => 'Package licenses';

  @override
  String get aboutLegalese => '© 2026 Itqan Applications\nGPL-3.0-or-later';

  @override
  String get aboutDeveloper => 'By Itqan Applications';

  @override
  String get aboutPrivacy =>
      'Rasikh works without internet, with no account and no tracking. Nothing is sent except the problem reports you choose to send.';

  @override
  String get reminderTitle => 'Today\'s plan';

  @override
  String reminderNew(String range) {
    return 'Memorize: $range';
  }

  @override
  String reminderRevise(String ranges) {
    return 'Revise: $ranges';
  }

  @override
  String reminderNewAndRevisions(String range, int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText revisions',
      one: 'one revision',
    );
    return 'Memorize: $range, plus $_temp0';
  }

  @override
  String get reminderChannelDescription =>
      'One reminder a day with the day\'s memorization and revision.';

  @override
  String get notifyPermissionWhy =>
      'Your device will ask to allow notifications. They are used only for this reminder.';

  @override
  String get notifyPermissionDenied =>
      'Notifications were not allowed, so the reminder stays off. You can allow them later in the device settings.';

  @override
  String get notifyBlocked =>
      'Notifications for Rasikh are off in the device settings, so reminders will not arrive.';

  @override
  String get feedbackTitle => 'Report a problem or send feedback';

  @override
  String get feedbackIntro =>
      'Your message goes to the developer. Nothing is sent until you tap Send.';

  @override
  String get feedbackKind => 'Type';

  @override
  String get feedbackKindBug => 'Problem';

  @override
  String get feedbackKindSuggestion => 'Suggestion';

  @override
  String get feedbackKindOther => 'Other';

  @override
  String get feedbackMessage => 'Your message';

  @override
  String get feedbackMessageHint => 'What happened, and what did you expect?';

  @override
  String get feedbackEmail => 'Email for a reply (optional)';

  @override
  String get feedbackEmailInvalid => 'Check the email address';

  @override
  String get feedbackIncludeLog => 'Include the error log';

  @override
  String get feedbackIncludeLogHint => 'Helps us find the cause';

  @override
  String get feedbackLogHint =>
      'The log holds technical details only: the error text and where it happened, the app version and the system. Your plan and history are not in it.';

  @override
  String get feedbackPreview => 'View what will be sent';

  @override
  String feedbackPending(String countText) {
    return 'Reports waiting to be sent: $countText';
  }

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSent => 'Sent. Thank you.';

  @override
  String get feedbackQueued => 'Saved. It will be sent when you are online.';

  @override
  String get feedbackRateLimited =>
      'You sent several reports in the last hour. Please try again a little later.';

  @override
  String get aboutCreditReports => 'Problem reports';

  @override
  String get aboutCreditReportsHint =>
      'Received through GlitchTip, an open source service.';

  @override
  String get aboutPrivacyBeta =>
      'This beta build checks for updates through Firebase App Distribution.';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get updatesPrompts => 'Update prompts';

  @override
  String get updatesCheckNow => 'Check for updates now';

  @override
  String updatesLastCheck(String date) {
    return 'Last checked: $date';
  }

  @override
  String updatesSkipped(String version) {
    return 'Skipped version: $version';
  }

  @override
  String get updatesShowSkipped => 'Show again';

  @override
  String get updatesNote =>
      'Beta build: updates come through Firebase App Distribution. Sign in once with your tester account.';

  @override
  String get updatesUpToDate => 'You have the latest version.';

  @override
  String get updatesCheckFailed =>
      'Could not check for updates right now. Try again later.';

  @override
  String get updatesSignInNeeded =>
      'Sign in with your tester account to get updates.';

  @override
  String get updatesUnavailable => 'Updates are not available in this build.';

  @override
  String get updatesChecking => 'Checking…';

  @override
  String get updateSheetTitle => 'A new version is available';

  @override
  String get updateSheetNotes => 'What\'s new';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Remind me later';

  @override
  String get updateSkip => 'Skip this version';

  @override
  String get updateNever => 'Don\'t ask again';

  @override
  String get updateNeverDone =>
      'Update prompts are off. You can turn them on again in Settings.';

  @override
  String get updateStarting => 'Downloading the update…';

  @override
  String get updateStartFailed =>
      'Could not update right now. You can install it from the tester invite email or the App Tester app.';

  @override
  String get updateDownloadFailed =>
      'Could not download the update. Check your connection and try again.';

  @override
  String get updateInstallFailed =>
      'Could not install the update. You can install it from the tester invite email or the App Tester app.';

  @override
  String get updateCancelled =>
      'The update was cancelled. You can try again any time.';

  @override
  String get onboardingSaveFailed =>
      'Setup could not be saved. Please try again.';

  @override
  String get notifyScheduleFailed =>
      'Reminders could not be set on this device. Try sending a test notification, or open the notification settings.';

  @override
  String get notifyTest => 'Send a test notification';

  @override
  String get notifyTestHint => 'One now, and another in about a minute';

  @override
  String get notifyTestTitle => 'Rasikh: test notification';

  @override
  String get notifyTestBody => 'This is how your daily reminder arrives.';

  @override
  String get notifyTestLaterBody =>
      'The scheduled one arrived too, so reminders work on your phone.';

  @override
  String get notifyTestSent =>
      'Test sent. If the second one doesn\'t arrive within a few minutes, see “Reminder not arriving?”.';

  @override
  String get notifyTestFailed => 'The test notification could not be sent.';

  @override
  String get notifyOpenSettings => 'Notification settings';

  @override
  String get notifyOpenAppSettings => 'App settings';

  @override
  String get notifyBackgroundRestricted =>
      'The system restricts Rasikh in the background, so reminders may not arrive.';

  @override
  String get notifyHelpTitle => 'Reminder not arriving?';

  @override
  String get notifyHelpBody =>
      'Some phones stop apps to save battery, so reminders arrive late or not at all. Open the app settings, then Battery, and allow Rasikh to run in the background (on some phones: “App launch”, then “Manage manually”). Also check that Rasikh\'s notifications are on in the notification settings. Opening Rasikh always sets the reminders again.';

  @override
  String get importSelectGroup => 'Select all';

  @override
  String get importClearGroup => 'Clear';

  @override
  String get importNoMatch => 'No surah matches';

  @override
  String juzCellStart(String n, String name) {
    return 'Juz $n, starts with $name';
  }

  @override
  String get strengthSubtitle =>
      'Choose for each juz or surah: solid or needs revision. What needs revision comes first in revision.';

  @override
  String get strengthAll => 'All at once';

  @override
  String get strengthEach => 'Or one by one';

  @override
  String strengthSummary(String solid, String weak) {
    return 'Solid: $solid, needs revision: $weak';
  }

  @override
  String get recommendedTitle => 'A plan for you';

  @override
  String get recommendedSubtitle =>
      'Built from your answers, so you can start right away.';

  @override
  String get recommendedLater => 'You can change the plan any time in Plan.';

  @override
  String get recommendedUse => 'Use this plan';

  @override
  String get recommendedPersonalize => 'Personalize';

  @override
  String get planJuzPerDay => 'A juz a day';

  @override
  String get recommendedWhyStarter =>
      'Because you are memorizing new material: daily memorization, near revision of what is recent, and far revision of the rest.';

  @override
  String get recommendedWhyWeekly =>
      'Because you are only revising and the amount is small: you go over all of it every week.';

  @override
  String get recommendedWhyJuz =>
      'Because you are only revising: a juz a day, so you go over everything in as many days as you have juz.';

  @override
  String get recommendedWhyMonthly =>
      'Because you know all or most of the Quran: a khatm every month, about a juz a day.';

  @override
  String get recommendedWhyNothing =>
      'You haven\'t marked anything as memorized yet. Revision appears once you add it in Progress.';

  @override
  String tourStepOf(String n, String total) {
    return '$n of $total';
  }

  @override
  String get tourSkip => 'Skip tour';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Got it';

  @override
  String get tourTaskTitle => 'Today\'s tasks';

  @override
  String get tourTaskBody =>
      'Each day Rasikh suggests what to memorize and revise. Done records it, Adjust changes the range if you read something else, and Not today puts it off, no harm done.';

  @override
  String get tourDaysTitle => 'Your days';

  @override
  String get tourDaysBody =>
      'Past days show what you did, coming days what is planned. Tap a day to see or change it, or to make it a rest day.';

  @override
  String get tourProgressBody =>
      'Your memorization map by surah, juz and hizb, and your statistics.';

  @override
  String get tourPlanBody =>
      'Your plan in plain words. Change the daily amount, the revision rules and rest days here.';

  @override
  String get tourMoreBody =>
      'History, settings, reminders and backups. You can replay this tour from here any time.';

  @override
  String get tourReplay => 'Replay app tour';

  @override
  String get importWholeTitle => 'I\'ve memorized the whole Quran';

  @override
  String get importWholeHint =>
      'Selects every juz at once; you can unselect any of them afterwards.';

  @override
  String get importWholeQuran => 'the whole Quran';

  @override
  String get recommendedWhyHafiz =>
      'Because you know the whole Quran: a khatm every month, about a juz a day.';

  @override
  String get planWholeMemorized =>
      'You\'ve memorized the whole Quran, so your plan is now for revision.';

  @override
  String get planNewTurnOff => 'Turn off new memorization';

  @override
  String get summaryEmptyRevision => 'No rules yet. Add a revision rule.';

  @override
  String get widgetLeftToday => 'left today';

  @override
  String widgetOfTotal(String total) {
    return 'of $total';
  }

  @override
  String widgetCount(String done, String total) {
    return '$done of $total';
  }

  @override
  String widgetMoreTasks(String count) {
    return '+$count more';
  }

  @override
  String get widgetStale => 'Open the app to see today\'s portion.';

  @override
  String get widgetTomorrow => 'Tomorrow';

  @override
  String get widgetTodayShort => 'Today';

  @override
  String get widgetProgressTitle => 'Progress';

  @override
  String widgetProgressPages(String memorized, String total) {
    return '$memorized of $total';
  }

  @override
  String get widgetProgressShareMemorized => 'of the mushaf memorized';

  @override
  String widgetProgressChart(String states) {
    return 'State of your memorization: $states';
  }

  @override
  String get widgetListSeparator => ', ';

  @override
  String get widgetProgressNothing => 'Nothing memorized yet';

  @override
  String get widgetProgressEmpty =>
      'You haven\'t marked what you\'ve memorized yet. Mark it once and your progress shows here.';

  @override
  String get widgetProgressEmptyShort =>
      'Mark what you\'ve memorized to see your progress here.';

  @override
  String get widgetProgressAction => 'Mark memorized';
}
