import 'package:rasikh_core/rasikh_core.dart';

import 'ranges.dart';

/// [text] folded for searching Arabic: no diacritics or tatweel, one form
/// of alef, ta marbuta as ha, alef maqsura as ya, Arabic-Indic digits as
/// Western ones, lower case.
String foldForSearch(String text) {
  final out = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    // Diacritics (harakat, tanween, shadda, sukun, dagger alef) and tatweel.
    if ((rune >= 0x064B && rune <= 0x065F) ||
        rune == 0x0670 ||
        rune == 0x0640) {
      continue;
    }
    out.write(switch (rune) {
      0x0623 || 0x0625 || 0x0622 || 0x0671 => 'ا',
      0x0629 => 'ه',
      0x0649 => 'ي',
      0x0624 => 'و',
      0x0626 => 'ي',
      >= 0x0660 && <= 0x0669 => '${rune - 0x0660}',
      >= 0x06F0 && <= 0x06F9 => '${rune - 0x06F0}',
      _ => String.fromCharCode(rune),
    });
  }
  return out.toString().trim();
}

/// Whether surah [number] matches the search [query]: its number, or part
/// of its Arabic or English name, ignoring diacritics and letter variants
/// (e.g. «بقره» finds البقرة, «٦٧» finds الملك).
bool surahMatches(String query, int number) {
  var q = foldForSearch(query);
  if (q.isEmpty) return true;
  // «سورة الملك» finds الملك.
  for (final prefix in const ['سوره ', 'surah ', 'sura ']) {
    if (q.startsWith(prefix)) q = q.substring(prefix.length).trim();
  }
  final asNumber = int.tryParse(q);
  if (asNumber != null) return asNumber == number;
  return foldForSearch(surahName(number)).contains(q) ||
      foldForSearch(Quran.surah(number).nameAr).contains(q) ||
      Quran.surah(number).nameEn.toLowerCase().contains(q);
}
