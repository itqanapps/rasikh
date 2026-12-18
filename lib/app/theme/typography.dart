import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Builds the Material text theme for the given UI language.
///
/// Arabic UI uses Noto Sans Arabic with Inter as fallback; English UI uses
/// Inter with Noto Sans Arabic as fallback, so Arabic script (surah names)
/// still renders. Display, headline and large title styles use Noto Kufi
/// Arabic.
TextTheme buildTextTheme(TextTheme base, {required bool arabic}) {
  final body = base.apply(
    fontFamily: arabic ? AppFonts.ui : AppFonts.latin,
    fontFamilyFallback: arabic ? const [AppFonts.latin] : const [AppFonts.ui],
  );
  TextStyle? title(TextStyle? s) => s?.copyWith(fontFamily: AppFonts.title);
  return body.copyWith(
    displayLarge: title(body.displayLarge),
    displayMedium: title(body.displayMedium),
    displaySmall: title(body.displaySmall),
    headlineLarge: title(body.headlineLarge),
    headlineMedium: title(body.headlineMedium),
    headlineSmall: title(body.headlineSmall),
    titleLarge: title(body.titleLarge),
  );
}

/// Text styles outside the Material type scale.
abstract final class AppTextStyles {
  /// Large screen title (e.g. "اليوم"), Noto Kufi Arabic.
  static TextStyle screenTitle(BuildContext context) {
    return TextStyle(
      fontFamily: AppFonts.title,
      fontFamilyFallback: const [AppFonts.latin],
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }

  /// Quranic content only (surah names and ranges like «الملك ١٣–٢٢»),
  /// set in Amiri to keep it apart from UI text.
  static TextStyle quran(
    BuildContext context, {
    double fontSize = 16,
    bool bold = false,
  }) {
    return TextStyle(
      fontFamily: AppFonts.quran,
      fontSize: fontSize,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      height: 1.4,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }
}
