import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import '../format/formatters.dart';
import '../format/ranges.dart';
import 'app_sheet.dart';
import 'quran_text.dart';

/// Lets the user pick a surah from a searchable list; returns its number.
Future<int?> showSurahPicker(BuildContext context, {int? selected}) =>
    showAppSheet<int>(context, builder: (_) => _SurahList(selected: selected));

class _SurahList extends ConsumerStatefulWidget {
  const _SurahList({this.selected});

  final int? selected;

  @override
  ConsumerState<_SurahList> createState() => _SurahListState();
}

class _SurahListState extends ConsumerState<_SurahList> {
  String _query = '';

  bool _matches(Surah s) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return '${s.number}' == q ||
        surahName(s.number).contains(q) ||
        s.nameEn.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final surahs = Quran.surahs.where(_matches).toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                hintText: l10n.surahSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: surahs.length,
              itemBuilder: (context, i) {
                final s = surahs[i];
                return ListTile(
                  selected: s.number == widget.selected,
                  selectedTileColor: c.primarySoft,
                  leading: SizedBox(
                    width: 32,
                    child: Text(
                      ref.number(s.number),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.muted),
                    ),
                  ),
                  title: QuranText(surahName(s.number), fontSize: 18),
                  trailing: Text(
                    l10n.ayahCount(s.ayahCount, ref.number(s.ayahCount)),
                    style: TextStyle(color: c.muted, fontSize: 12),
                  ),
                  onTap: () => Navigator.pop(context, s.number),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
