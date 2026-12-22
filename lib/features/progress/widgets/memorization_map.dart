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
import 'unit_state_shape.dart';

/// Accessible name of a map unit, e.g. «سورة الملك» or «الجزء ٣».
String unitName(
  AppLocalizations l10n,
  QuranDivision division,
  int unit,
  String Function(int) n,
) => switch (division) {
  QuranDivision.surah => l10n.surahUnit(l10n.surahName(unit)),
  QuranDivision.juz => l10n.juzCell(n(unit)),
  _ => l10n.hizbCell(n(unit)),
};

/// The legend of the map states. Tapping an item highlights the cells in
/// that state; tapping it again shows all.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key, required this.selected, required this.onSelect});

  /// The highlighted state, if any.
  final UnitState? selected;
  final ValueChanged<UnitState?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Wrap(
      children: [
        for (final state in UnitState.values)
          _LegendItem(
            state: state,
            label: l10n.unitStateLabel(state),
            selected: state == selected,
            onTap: () => onSelect(state == selected ? null : state),
            colors: c,
            semanticLabel: l10n.mapShowOnly(l10n.unitStateLabel(state)),
          ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.state,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
    required this.semanticLabel,
  });

  final UnitState state;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppColors colors;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
        child: SizedBox(
          height: 48,
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: selected ? c.primarySoft : Colors.transparent,
                border: Border.all(
                  color: selected ? c.primary : Colors.transparent,
                ),
                borderRadius: BorderRadius.circular(AppRadii.cardSmall),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StateSwatch(state: state),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : null,
                      color: selected ? c.ink : c.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
    this.highlight,
  });

  final ProgressView view;
  final QuranDivision division;
  final ValueChanged<int> onTap;

  /// When set, cells in other states are dimmed.
  final UnitState? highlight;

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
      final name = unitName(l10n, division, unit, ref.number);
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      );
      return Semantics(
        button: true,
        label: l10n.mapCellLabel(name, l10n.unitStateLabel(state)),
        excludeSemantics: true,
        child: AnimatedOpacity(
          opacity: highlight == null || highlight == state ? 1 : 0.2,
          duration: const Duration(milliseconds: 150),
          child: CustomPaint(
            painter: UnitStatePainter(
              state: state,
              colors: c,
              textDirection: Directionality.of(context),
              radius: 8,
              edgeGap: 9,
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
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
                        color: onUnitState(c, state),
                      ),
                    ),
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
