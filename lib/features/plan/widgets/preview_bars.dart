import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/track_dot.dart';

/// The expected size of each day's portion as stacked bars per track (far
/// on top, new at the bottom). Rest days stay empty.
class PreviewBars extends ConsumerWidget {
  const PreviewBars({super.key, required this.days});

  final List<DayPlan> days;

  static const _height = 72.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final dates = ref.dateFormatter(context);
    final fmt = ref.rangeFormatter(context);

    double pages(DayPlan day, Track track) => day.tasks
        .where((t) => t.track == track)
        .fold(0.0, (sum, t) => sum + t.pages);
    final max = days
        .map((d) => d.tasks.fold(0.0, (sum, t) => sum + t.pages))
        .fold(0.0, math.max);

    Widget bar(double value, Track track) => Container(
      height: max == 0 ? 0 : math.max(2, (_height - 8) * value / max),
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: trackColor(c, track),
        borderRadius: BorderRadius.circular(2),
      ),
    );

    String describe(DayPlan day) {
      if (day.tasks.isEmpty) {
        return l10n.previewDayEmpty(dates.short(day.date));
      }
      return l10n.previewDay(
        dates.short(day.date),
        [
          for (final t in day.tasks)
            '${l10n.trackShort(t.track)} ${fmt.pageCount(t.pages)}',
        ].join(l10n.listSeparator),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, day) in days.indexed) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    label: describe(day),
                    excludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final track in Track.values.reversed)
                          if (pages(day, track) > 0)
                            bar(pages(day, track), track),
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
            for (final (i, day) in days.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    dates.weekdayShort(day.date),
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(fontSize: 10, color: c.muted),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          children: [
            for (final track in Track.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: trackColor(c, track),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.trackShort(track),
                    style: TextStyle(fontSize: 11, color: c.inkSoft),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
