import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../progress_view.dart';

/// Pages memorized and revised per week as a row of stacked bars, drawn
/// with plain widgets. The newest week is at the end.
class ActivityBars extends ConsumerWidget {
  const ActivityBars({super.key, required this.weeks});

  final List<WeekActivity> weeks;

  static const _height = 96.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final dates = ref.dateFormatter(context);
    final max = weeks.map((w) => w.total).fold(0.0, math.max);
    final current = weeks.last;

    Widget bar(double pages, Color color) => Container(
      height: max == 0 ? 0 : _height * pages / max,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          current.total == 0
              ? l10n.statsThisWeekNone
              : l10n.statsThisWeek(fmt.pageCount(current.total)),
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, w) in weeks.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    label: l10n.statsWeekLabel(
                      dates.short(w.start),
                      fmt.pageCount(w.newPages),
                      fmt.pageCount(w.revisedPages),
                    ),
                    excludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (w.revisedPages > 0) bar(w.revisedPages, c.trackFar),
                        if (w.revisedPages > 0 && w.newPages > 0)
                          const SizedBox(height: 2),
                        if (w.newPages > 0) bar(w.newPages, c.trackNew),
                        if (w.total == 0) Container(height: 2, color: c.line),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            for (final (i, w) in weeks.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dates.dayNumber(w.start),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: c.muted),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _Key(color: c.trackNew, label: l10n.trackShortNew),
            const SizedBox(width: AppSpacing.md),
            _Key(color: c.trackFar, label: l10n.statsRevision),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: context.colors.inkSoft),
        ),
      ],
    );
  }
}
