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

/// Latin letters with diacritics ([_marked]) and their plain letters
/// ([_plain]), at the same positions.
const _marked = 'āáàâäãīíìîïūúùûüēéèêōóôḥẖṣšḍḏṭṯẓžġǧḳṛ';
const _plain = 'aaaaaaiiiiiuuuuueeeeooohhssddttzzgjkr';

/// A leading Arabic article written apart: "al-", "an ", "ash-", "ad ".
final _latinArticle = RegExp(r"^a(?:l|n|r|s|sh|t|th|z|d|dh)[\s\-'`ʿʾ’‘]+");

final _notLatinAlnum = RegExp('[^a-z0-9]');

/// [text] in lower case with Latin diacritics dropped.
String _latinBase(String text) {
  final out = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final at = _marked.indexOf(char);
    out.write(at < 0 ? char : _plain[at]);
  }
  return out.toString().trim();
}

/// Search forms of a transliterated name or query: plain letters and digits
/// only (no diacritics, apostrophes, hyphens or spaces), with and without a
/// leading article. A query may also have "al" joined to the word
/// ("albaqara").
List<String> latinSearchForms(String text, {bool query = false}) {
  final base = _latinBase(text);
  final full = base.replaceAll(_notLatinAlnum, '');
  final article = _latinArticle.firstMatch(base);
  var bare = article == null
      ? null
      : base.substring(article.end).replaceAll(_notLatinAlnum, '');
  if (bare == null && query && full.startsWith('al') && full.length >= 5) {
    bare = full.substring(2);
  }
  return [if (full.isNotEmpty) full, if (bare != null && bare.isNotEmpty) bare];
}

final _latinNames = [
  for (var n = 1; n <= Quran.surahCount; n++)
    latinSearchForms(Quran.surah(n).nameEn),
];

/// Whether surah [number] matches the search [query]: its number, or part
/// of its Arabic or English name, ignoring diacritics and letter variants
/// (e.g. «بقره» finds البقرة, «٦٧» finds الملك, "al baqara" and "baqarah"
/// find Al-Baqarah).
bool surahMatches(String query, int number) {
  var q = foldForSearch(query);
  if (q.isEmpty) return true;
  // «سورة الملك» finds الملك.
  for (final prefix in const ['سوره ', 'surah ', 'sura ']) {
    if (q.startsWith(prefix)) q = q.substring(prefix.length).trim();
  }
  final asNumber = int.tryParse(q);
  if (asNumber != null) return asNumber == number;
  if (foldForSearch(arabicSurahName(number)).contains(q) ||
      foldForSearch(Quran.surah(number).nameAr).contains(q)) {
    return true;
  }
  final names = _latinNames[number - 1];
  return latinSearchForms(
    q,
    query: true,
  ).any((form) => names.any((name) => name.contains(form)));
}
