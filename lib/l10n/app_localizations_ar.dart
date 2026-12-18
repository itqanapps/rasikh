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
}
