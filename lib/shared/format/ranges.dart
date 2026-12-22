import 'package:rasikh_core/rasikh_core.dart';

import '../../l10n/app_localizations.dart';
import 'digits.dart';

final _marks = RegExp(
  '[\u0610-\u061A\u064B-\u0652\u0654-\u065F\u0670'
  '\u06D6-\u06ED\u0640]',
);

/// Names whose stored (genitive) spelling reads oddly on its own.
const _nameOverrides = {34: 'سبأ', 78: 'النبأ'};

/// The Arabic name of [surah] (1..114) for display: without diacritics, as
/// in «الملك».
String arabicSurahName(int surah) =>
    _nameOverrides[surah] ??
    Quran.surah(surah).nameAr
        .replaceAll('\u0627\u0653', '\u0622')
        .replaceAll(_marks, '');

/// The transliterated name of [surah] (1..114), as in "Al-Mulk".
String latinSurahName(int surah) => Quran.surah(surah).nameEn;

/// Surah names in the UI language.
extension SurahNames on AppLocalizations {
  /// Whether surah names and ranges are in Arabic script (Arabic UI) rather
  /// than transliterated.
  bool get arabicSurahNames => localeName == 'ar';

  /// The name of [surah] (1..114): Arabic in the Arabic UI («الملك»),
  /// transliterated otherwise ("Al-Mulk").
  String surahName(int surah) =>
      arabicSurahNames ? arabicSurahName(surah) : latinSurahName(surah);
}

/// Formats ayah ranges, page spans and amounts for display.
///
/// Ranges read like «الملك ١٣–٢٢», «الملك» (whole surah) or
/// «التحريم ١ – الملك ١٢» (across surahs); in English "Al-Mulk 13–22".
/// Every number goes through the digit style.
class RangeFormatter {
  /// Creates a formatter for [l10n] and [digits].
  const RangeFormatter(this.l10n, this.digits, {this.layout = madaniLayout});

  final AppLocalizations l10n;
  final DigitStyle digits;
  final MushafLayout layout;

  String _n(int value) => formatInt(value, digits);

  /// One range, e.g. «الملك ١٣–٢٢».
  String range(AyahRange range) {
    final from = AyahRef.fromIndex(range.start);
    final to = AyahRef.fromIndex(range.end);
    final startsSurah = from.ayah == 1;
    final endsSurah = to.ayah == Quran.surah(to.surah).ayahCount;
    String surahName(int surah) => l10n.surahName(surah);
    if (from.surah == to.surah) {
      final name = surahName(from.surah);
      if (startsSurah && endsSurah) return name;
      if (from.ayah == to.ayah) return '$name ${_n(from.ayah)}';
      return '$name ${_n(from.ayah)}–${_n(to.ayah)}';
    }
    if (startsSurah && endsSurah) {
      return '${surahName(from.surah)} – ${surahName(to.surah)}';
    }
    return '${surahName(from.surah)} ${_n(from.ayah)} – '
        '${surahName(to.surah)} ${_n(to.ayah)}';
  }

  /// Several ranges joined with the list separator, listing at most [max]
  /// and summing up the rest, e.g. «البقرة ١–٥، الملك، و٣ مقاطع أخرى».
  String ranges(RangeSet set, {int max = 2}) {
    final all = set.ranges;
    if (all.length <= max + 1) return all.map(range).join(l10n.listSeparator);
    final shown = all.take(max).map(range).join(l10n.listSeparator);
    return l10n.rangesAndMore(shown, all.length - max, _n(all.length - max));
  }

  /// The pages a set of ranges lies on, e.g. «ص ٥٥٩–٥٦٢» or «ص ٥٦٣».
  String pages(RangeSet set) {
    final from = layout.pageOf(set.first);
    final to = layout.pageOf(set.last);
    return from == to
        ? l10n.pageNote(_n(from))
        : l10n.pageSpanNote(_n(from), _n(to));
  }

  /// A page amount, rounded to half pages, e.g. «٤ صفحات».
  String pageCount(double pages) {
    final rounded = roundPagesForDisplay(pages);
    final whole = rounded == rounded.roundToDouble();
    final text = whole
        ? _n(rounded.round())
        : applyDigitStyle(
            rounded.toStringAsFixed(1),
            digits,
          ).replaceAll('.', digits == DigitStyle.arabicIndic ? '٫' : '.');
    return l10n.pageCount(whole ? rounded.round() : rounded, text);
  }

  /// An ayah count, e.g. «١٠ آيات».
  String ayahCount(int count) => l10n.ayahCount(count, _n(count));
}
