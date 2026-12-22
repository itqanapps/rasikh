import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/quran_text.dart';
import '../import_portion.dart';

/// The 30 juz as a grid; each cell shows the juz number and the surah it
/// starts in.
class JuzGrid extends ConsumerWidget {
  const JuzGrid({super.key, required this.selected, required this.onToggle});

  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.7,
      children: [
        for (var n = 1; n <= 30; n++)
          _JuzCell(
            number: ref.number(n),
            firstSurah: l10n.surahName(juzFirstSurah(n)),
            semantics: l10n.juzCellStart(
              ref.number(n),
              l10n.surahName(juzFirstSurah(n)),
            ),
            selected: selected.contains(n),
            onTap: () => onToggle(n),
          ),
      ],
    );
  }
}

class _JuzCell extends StatelessWidget {
  const _JuzCell({
    required this.number,
    required this.firstSurah,
    required this.semantics,
    required this.selected,
    required this.onTap,
  });

  final String number;
  final String firstSurah;
  final String semantics;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = selected ? c.surface : c.ink;
    return Semantics(
      label: semantics,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.mapEstablished : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? c.mapEstablished : c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                number,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ink,
                  height: 1.2,
                ),
              ),
              QuranText(
                firstSurah,
                fontSize: 14,
                maxLines: 1,
                textAlign: TextAlign.center,
                color: selected ? c.surface : c.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
