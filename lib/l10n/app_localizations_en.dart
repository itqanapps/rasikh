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
}
