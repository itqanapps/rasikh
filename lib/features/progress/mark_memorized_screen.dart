import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/clock.dart';
import '../../app/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/formatters.dart';
import '../../shared/format/surah_search.dart';
import '../../shared/widgets/segmented_control.dart';
import '../onboarding/widgets/juz_grid.dart';
import '../onboarding/widgets/onboarding_page.dart';
import '../onboarding/widgets/surah_checklist.dart';
import '../onboarding/widgets/whole_quran_card.dart';
import 'progress_actions.dart';

/// Opens the page for marking juz or surahs as memorized (known well).
void openMarkMemorized(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const MarkMemorizedScreen()));

enum _PickBy { juz, surah }

/// Marks whole juz or surahs as memorized, with the same pickers as setup.
/// The picked material is recorded as known well (`Imported`, solid).
class MarkMemorizedScreen extends ConsumerStatefulWidget {
  const MarkMemorizedScreen({super.key});

  @override
  ConsumerState<MarkMemorizedScreen> createState() =>
      _MarkMemorizedScreenState();
}

class _MarkMemorizedScreenState extends ConsumerState<MarkMemorizedScreen> {
  _PickBy _by = _PickBy.juz;
  final _juz = <int>{};
  final _surahs = <int>{};
  String _query = '';
  final _search = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(Set<int> set, int n) =>
      setState(() => set.contains(n) ? set.remove(n) : set.add(n));

  void _toggleSurahs(List<int> surahs) => setState(() {
    if (surahs.every(_surahs.contains)) {
      _surahs.removeAll(surahs);
    } else {
      _surahs.addAll(surahs);
    }
  });

  RangeSet get _picked => RangeSet([
    for (final j in _juz) madaniLayout.unitRange(QuranDivision.juz, j),
    for (final s in _surahs) Quran.surah(s).range,
  ]);

  bool get _whole => _picked.size == Quran.ayahCount;

  /// Picks every juz, or clears the selection if it is the whole Quran.
  void _toggleWhole() => setState(() {
    final whole = _whole;
    _juz.clear();
    _surahs.clear();
    if (!whole) _juz.addAll([for (var j = 1; j <= 30; j++) j]);
  });

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(progressActionsProvider)
        .markKnown(_picked, ref.read(todayProvider));
    if (mounted) Navigator.pop(context);
  }

  String _summary(AppLocalizations l10n) {
    if (_whole) return l10n.importSelected(l10n.importWholeQuran);
    final parts = [
      if (_juz.isNotEmpty) l10n.juzCount(_juz.length, ref.number(_juz.length)),
      if (_surahs.isNotEmpty)
        l10n.surahCount(_surahs.length, ref.number(_surahs.length)),
    ];
    return parts.isEmpty
        ? l10n.importNothing
        : l10n.importSelected(parts.join(l10n.listSeparator));
  }

  List<Widget> _surahList(AppLocalizations l10n) {
    final search = TextField(
      controller: _search,
      decoration: InputDecoration(
        hintText: l10n.surahSearchHint,
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (q) => setState(() => _query = q),
    );
    if (_query.trim().isNotEmpty) {
      final found = [
        for (var s = 1; s <= Quran.surahCount; s++)
          if (surahMatches(_query, s)) s,
      ];
      return [
        search,
        if (found.isEmpty)
          Text(
            l10n.importNoMatch,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.muted),
          )
        else
          SurahChecklist(
            surahs: found,
            selected: _surahs,
            onToggle: (s) => _toggle(_surahs, s),
          ),
      ];
    }
    return [
      search,
      for (final juz in surahsByJuz.keys)
        SurahGroup(
          juz: juz,
          selected: _surahs,
          onToggle: (s) => _toggle(_surahs, s),
          onToggleAll: _toggleSurahs,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nothing = _juz.isEmpty && _surahs.isEmpty;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: OnboardingPage(
          title: l10n.importTitle,
          subtitle: l10n.importSubtitle,
          body: [
            WholeQuranCard(selected: _whole, onToggle: _toggleWhole),
            SegmentedControl<_PickBy>(
              segments: [
                Segment(_PickBy.juz, l10n.importByJuz),
                Segment(_PickBy.surah, l10n.importBySurah),
              ],
              selected: _by,
              onChanged: (by) => setState(() => _by = by),
            ),
            if (_by == _PickBy.juz)
              JuzGrid(selected: _juz, onToggle: (j) => _toggle(_juz, j))
            else
              ..._surahList(l10n),
          ],
          footer: [
            Text(
              _summary(l10n),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.colors.muted),
            ),
            OnboardingButton(
              label: l10n.save,
              onPressed: nothing || _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
