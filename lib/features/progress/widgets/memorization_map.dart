import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../progress_view.dart';
import 'map_style.dart';

/// Accessible name of a map unit, e.g. «سورة الملك» or «الجزء ٣».
String unitName(
  AppLocalizations l10n,
  QuranDivision division,
  int unit,
  String Function(int) n,
) => switch (division) {
  QuranDivision.surah => l10n.surahUnit(surahName(unit)),
  QuranDivision.juz => l10n.juzCell(n(unit)),
  _ => l10n.hizbCell(n(unit)),
};

/// The legend of the map colors.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final state in UnitState.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Swatch(state: state, size: 10),
              const SizedBox(width: 5),
              Text(
                l10n.unitStateLabel(state),
                style: TextStyle(fontSize: 12, color: c.inkSoft),
              ),
            ],
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.state, required this.size});

  final UnitState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = unitStateColor(context.colors, state);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(3),
        border: state == UnitState.due
            ? Border.all(color: dueRingColor(fill), width: 1.5)
            : null,
      ),
    );
  }
}

/// A grid of the units of [division] in mushaf order, colored by state.
class MemorizationMap extends ConsumerWidget {
  const MemorizationMap({
    super.key,
    required this.view,
    required this.division,
    required this.onTap,
  });

  final ProgressView view;
  final QuranDivision division;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final count = view.layout.unitCount(division);
    final columns = division == QuranDivision.juz ? 6 : 10;
    final height = division == QuranDivision.juz ? 48.0 : 32.0;
    final rows = (count / columns).ceil();

    Widget cell(int unit) {
      final state = view.unitState(division, unit);
      final fill = unitStateColor(c, state);
      final name = unitName(l10n, division, unit, ref.number);
      return Semantics(
        button: true,
        label: l10n.mapCellLabel(name, l10n.unitStateLabel(state)),
        excludeSemantics: true,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: state == UnitState.due
                ? BorderSide(color: dueRingColor(fill), width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onTap(unit),
            child: SizedBox(
              height: height,
              child: Center(
                child: Text(
                  ref.number(unit),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: onUnitStateColor(c, fill),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var r = 0; r < rows; r++)
          Padding(
            padding: EdgeInsets.only(top: r == 0 ? 0 : 4),
            child: Row(
              children: [
                for (var col = 0; col < columns; col++) ...[
                  if (col > 0) const SizedBox(width: 4),
                  Expanded(
                    child: r * columns + col < count
                        ? cell(r * columns + col + 1)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
