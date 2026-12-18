// Generates `packages/rasikh_core/lib/src/quran/madani_data.g.dart` from a
// local clone of quran_android (https://github.com/quran/quran_android).
//
// Usage (from the repository root):
//   dart run tool/gen_quran_data.dart <path-to-quran_android-clone>
//
// The clone is only read and parsed as text; nothing in it is executed.
import 'dart:io';

const _dataSourcePath =
    'pages/data/madani/src/main/kotlin/com/quran/labs/androidquran/pages/'
    'data/madani/MadaniDataSource.kt';
const _namesEnPath = 'common/ui/core/src/main/res/values/sura_names.xml';
const _namesArPath = 'common/ui/core/src/main/res/values-ar/sura_names.xml';
const _outputPath = 'packages/rasikh_core/lib/src/quran/madani_data.g.dart';

const _surahCount = 114;
const _ayahCount = 6236;
const _pageCount = 604;
const _rubCount = 240;
const _juzCount = 30;

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run tool/gen_quran_data.dart <clone-path>');
    exit(64);
  }
  final root = args.single;
  final kotlin = _read(root, _dataSourcePath);

  final ayahCounts = _intArray(kotlin, 'numberOfAyahsForSuraArray');
  final pageSurahs = _intArray(kotlin, 'suraForPageArray');
  final pageAyahs = _intArray(kotlin, 'ayahForPageArray');
  final juzPages = _intArray(kotlin, 'pageForJuzArray');
  final makki = _boolArray(kotlin, 'isMakkiBySuraArray');
  final quarters = _suraAyahArray(kotlin, 'quartersArray');
  final namesEn = _stringArray(_read(root, _namesEnPath), 'sura_names');
  final namesAr = _stringArray(_read(root, _namesArPath), 'sura_names');

  _check(ayahCounts.length == _surahCount, 'surah count');
  _check(ayahCounts.fold(0, (a, b) => a + b) == _ayahCount, 'ayah count');
  _check(makki.length == _surahCount, 'makki flags');
  _check(namesEn.length == _surahCount, 'English names');
  _check(namesAr.length == _surahCount, 'Arabic names');
  _check(pageSurahs.length == _pageCount, 'page surahs');
  _check(pageAyahs.length == _pageCount, 'page ayahs');
  _check(quarters.length == _rubCount, 'rub count');
  _check(juzPages.length == _juzCount, 'juz pages');

  final surahStarts = <int>[];
  var next = 1;
  for (final count in ayahCounts) {
    surahStarts.add(next);
    next += count;
  }
  int toIndex(int surah, int ayah) {
    _check(surah >= 1 && surah <= _surahCount, 'surah $surah');
    _check(ayah >= 1 && ayah <= ayahCounts[surah - 1], 'ayah $surah:$ayah');
    return surahStarts[surah - 1] + ayah - 1;
  }

  final pageStarts = [
    for (var i = 0; i < _pageCount; i++) toIndex(pageSurahs[i], pageAyahs[i]),
  ];
  final rubStarts = [for (final (s, a) in quarters) toIndex(s, a)];
  final juzStarts = [for (var j = 0; j < _juzCount; j++) rubStarts[j * 8]];

  _check(_increasing(pageStarts) && pageStarts.first == 1, 'page order');
  _check(_increasing(rubStarts) && rubStarts.first == 1, 'rub order');
  int pageOf(int index) => pageStarts.lastIndexWhere((s) => s <= index) + 1;
  for (var j = 0; j < _juzCount; j++) {
    _check(pageOf(juzStarts[j]) == juzPages[j], 'juz ${j + 1} start page');
  }

  final out = File(_outputPath)
    ..writeAsStringSync(
      _render(
        ayahCounts: ayahCounts,
        pageStarts: pageStarts,
        rubStarts: rubStarts,
        juzStarts: juzStarts,
        namesAr: namesAr,
        namesEn: namesEn,
        makki: makki,
      ),
    );
  final format = Process.runSync('dart', ['format', out.path]);
  if (format.exitCode != 0) {
    stderr.writeln(format.stderr);
    exit(1);
  }
  stdout.writeln('Wrote ${out.path}');
}

String _read(String root, String relative) =>
    File('$root/$relative').readAsStringSync();

void _check(bool condition, String what) {
  if (!condition) throw StateError('Validation failed: $what');
}

bool _increasing(List<int> values) {
  for (var i = 1; i < values.length; i++) {
    if (values[i] <= values[i - 1]) return false;
  }
  return true;
}

/// Returns the body between the parentheses of `<name> = <call>(...)`.
String _arrayBody(String source, String name) {
  final match = RegExp('\\b$name\\s*(?::[^=]*)?=\\s*\\w+\\s*\\(')
      .firstMatch(source);
  if (match == null) throw StateError('Array $name not found');
  var depth = 1;
  var i = match.end;
  while (depth > 0) {
    final c = source[i++];
    if (c == '(') depth++;
    if (c == ')') depth--;
  }
  return source
      .substring(match.end, i - 1)
      .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');
}

List<int> _intArray(String source, String name) => [
  for (final m in RegExp(r'-?\d+').allMatches(_arrayBody(source, name)))
    int.parse(m[0]!),
];

List<bool> _boolArray(String source, String name) => [
  for (final m in RegExp(r'true|false').allMatches(_arrayBody(source, name)))
    m[0] == 'true',
];

List<(int, int)> _suraAyahArray(String source, String name) => [
  for (final m in RegExp(
    r'SuraAyah\(\s*(\d+)\s*,\s*(\d+)\s*\)',
  ).allMatches(_arrayBody(source, name)))
    (int.parse(m[1]!), int.parse(m[2]!)),
];

List<String> _stringArray(String xml, String name) {
  final array = RegExp(
    '<string-array name="$name">(.*?)</string-array>',
    dotAll: true,
  ).firstMatch(xml);
  if (array == null) throw StateError('String array $name not found');
  return [
    for (final m in RegExp(
      r'<item>(.*?)</item>',
      dotAll: true,
    ).allMatches(array[1]!))
      _unescapeXml(m[1]!.trim()),
  ];
}

String _unescapeXml(String s) => s
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll(r"\'", "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

String _render({
  required List<int> ayahCounts,
  required List<int> pageStarts,
  required List<int> rubStarts,
  required List<int> juzStarts,
  required List<String> namesAr,
  required List<String> namesEn,
  required List<bool> makki,
}) {
  final b = StringBuffer()
    ..writeln('// GENERATED FILE, DO NOT EDIT BY HAND.')
    ..writeln('// Generated by tool/gen_quran_data.dart.')
    ..writeln('//')
    ..writeln(
      '// Derived from quran_android (https://github.com/quran/quran_android),',
    )
    ..writeln('// licensed under the GNU General Public License v3.0:')
    ..writeln(
      '// MadaniDataSource.kt (Madani 604-page mushaf) and sura_names.xml.',
    )
    ..writeln()
    ..writeln('// Ayah indices are global, 1..6236 in mushaf order.')
    ..writeln('// dart format off')
    ..writeln();
  _list(
    b,
    'Number of ayahs in each surah, by surah number.',
    'int',
    'madaniSurahAyahCounts',
    ayahCounts.map((e) => '$e'),
    14,
  );
  _list(
    b,
    'First ayah index of each page (604 pages).',
    'int',
    'madaniPageStarts',
    pageStarts.map((e) => '$e'),
    10,
  );
  _list(
    b,
    "First ayah index of each rub' al-hizb (240 quarters).",
    'int',
    'madaniRubStarts',
    rubStarts.map((e) => '$e'),
    10,
  );
  _list(
    b,
    "First ayah index of each juz (every 8th rub').",
    'int',
    'madaniJuzStarts',
    juzStarts.map((e) => '$e'),
    10,
  );
  _list(
    b,
    'Whether each surah is Makki.',
    'bool',
    'madaniSurahIsMakki',
    makki.map((e) => '$e'),
    10,
  );
  _list(
    b,
    'Arabic surah names.',
    'String',
    'madaniSurahNamesAr',
    namesAr.map(_quote),
    1,
  );
  _list(
    b,
    'Transliterated surah names.',
    'String',
    'madaniSurahNamesEn',
    namesEn.map(_quote),
    1,
  );
  b.writeln('// dart format on');
  return b.toString();
}

void _list(
  StringBuffer b,
  String doc,
  String type,
  String name,
  Iterable<String> items,
  int perLine,
) {
  final values = items.toList();
  b
    ..writeln('/// $doc')
    ..writeln('const List<$type> $name = [');
  for (var i = 0; i < values.length; i += perLine) {
    final row = values.skip(i).take(perLine).join(', ');
    b.writeln('  $row,');
  }
  b
    ..writeln('];')
    ..writeln();
}

String _quote(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";
