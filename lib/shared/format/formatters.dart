import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/preferences.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import 'dates.dart';
import 'digits.dart';
import 'ranges.dart';

/// Formatters configured from the current settings, for use in `build`.
extension FormattersRef on WidgetRef {
  /// Digit style from settings.
  DigitStyle get digits => watch(digitStyleProvider);

  /// Formats an integer in the user's digit style.
  String number(int value) => formatInt(value, digits);

  /// A time of day as 24-hour `HH:mm` in the user's digit style.
  String time(TimeOfDay t) => applyDigitStyle(
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}',
    digits,
  );

  /// Range and amount formatter for the current locale and digit style.
  RangeFormatter rangeFormatter(BuildContext context) =>
      RangeFormatter(AppLocalizations.of(context), digits);

  /// Date formatter for the current locale and calendar settings.
  DateFormatter dateFormatter(BuildContext context) =>
      DateFormatter.fromSettings(
        AppLocalizations.of(context),
        watch(settingsProvider),
      );
}
