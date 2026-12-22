import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/quran_text.dart';
import '../import_portion.dart';

/// Surah numbers grouped by the juz they start in, in mushaf order.
final Map<int, List<int>> surahsByJuz = () {
  final groups = <int, List<int>>{};
  for (var s = 1; s <= Quran.surahCount; s++) {
    (groups[surahJuz(s)] ??= []).add(s);
  }
  return groups;
}();

/// The surahs that start in one juz, under a heading with a button that
/// selects (or clears) all of them when there are several.
class SurahGroup extends ConsumerWidget {
  const SurahGroup({
    super.key,
    required this.juz,
    required this.selected,
    required this.onToggle,
    required this.onToggleAll,
  });

  final int juz;
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  final ValueChanged<List<int>> onToggleAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final surahs = surahsByJuz[juz]!;
    final all = surahs.every(selected.contains);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.juzCell(ref.number(juz)),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.muted,
                ),
              ),
            ),
            if (surahs.length > 1)
              TextButton(
                onPressed: () => onToggleAll(surahs),
                style: TextButton.styleFrom(foregroundColor: c.primary),
                child: Text(
                  all ? l10n.importClearGroup : l10n.importSelectGroup,
                ),
              )
            else
              const SizedBox(height: 40),
          ],
        ),
        SurahChecklist(surahs: surahs, selected: selected, onToggle: onToggle),
      ],
    );
  }
}

/// Surahs as a list of names that can be ticked.
class SurahChecklist extends StatelessWidget {
  const SurahChecklist({
    super.key,
    required this.surahs,
    required this.selected,
    required this.onToggle,
  });

  final List<int> surahs;
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.line),
      ),
      child: Column(
        children: [
          for (final (i, s) in surahs.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.line),
            _SurahRow(
              surah: s,
              selected: selected.contains(s),
              onTap: () => onToggle(s),
            ),
          ],
        ],
      ),
    );
  }
}

class _SurahRow extends ConsumerWidget {
  const _SurahRow({
    required this.surah,
    required this.selected,
    required this.onTap,
  });

  final int surah;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final ayahs = Quran.surah(surah).ayahCount;
    return Semantics(
      label: l10n.surahCell(ref.number(surah), l10n.surahName(surah)),
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 14, 4),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  size: 22,
                  color: selected ? c.primary : c.line,
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 30,
                  child: Text(
                    ref.number(surah),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: c.muted),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: QuranText(
                    l10n.surahName(surah),
                    fontSize: 18,
                    bold: selected,
                  ),
                ),
                Text(
                  l10n.ayahCount(ayahs, ref.number(ayahs)),
                  style: TextStyle(fontSize: 12, color: c.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
