import 'package:material_ui/material_ui.dart';

import '../../app/theme/typography.dart';

/// Quranic content (surah names and ranges) in Amiri, always laid out
/// right-to-left so numbers stay after the surah name in every locale.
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

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign:
          textAlign ??
          (Directionality.of(context) == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: AppTextStyles.quran(
        context,
        fontSize: fontSize,
        bold: bold,
      ).copyWith(color: color),
    );
  }
}
