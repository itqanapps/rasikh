import 'package:material_ui/material_ui.dart';

import '../../app/theme/typography.dart';
import '../../l10n/app_localizations.dart';
import '../format/ranges.dart';

/// Quranic content (surah names and ranges).
///
/// In the Arabic UI it is set in Amiri, always laid out right-to-left so
/// numbers stay after the surah name. In other languages names are
/// transliterated, so it is ordinary UI text in the surrounding direction,
/// slightly smaller to match the UI font's size.
class QuranText extends StatelessWidget {
  const QuranText(
    this.text, {
    super.key,
    this.fontSize = 16,
    this.bold = false,
    this.color,
    this.maxLines,
    this.textAlign,
  });

  final String text;
  final double fontSize;
  final bool bold;
  final Color? color;
  final int? maxLines;

  /// Defaults to the start side of the surrounding text direction.
  final TextAlign? textAlign;

  /// UI font size matching an Amiri [fontSize].
  static double latinSize(double fontSize) => (fontSize * 0.85).roundToDouble();

  @override
  Widget build(BuildContext context) {
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    if (!AppLocalizations.of(context).arabicSurahNames) {
      return Text(
        text,
        textAlign: textAlign ?? TextAlign.start,
        maxLines: maxLines,
        overflow: overflow,
        style: TextStyle(
          fontSize: latinSize(fontSize),
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          height: 1.35,
          color: color ?? Theme.of(context).colorScheme.onSurface,
        ),
      );
    }
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign:
          textAlign ??
          (Directionality.of(context) == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left),
      maxLines: maxLines,
      overflow: overflow,
      style: AppTextStyles.quran(
        context,
        fontSize: fontSize,
        bold: bold,
      ).copyWith(color: color),
    );
  }
}
