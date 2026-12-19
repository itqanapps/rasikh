import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/quran_text.dart';

/// A typical day of a plan computed by the engine: one line per task.
class TypicalDay extends ConsumerWidget {
  const TypicalDay({super.key, required this.day, required this.emptyText});

  final DayPlan day;

  /// Shown when the day has no tasks.
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final label = TextStyle(fontSize: 13, color: c.inkSoft);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.primary.withValues(alpha: .2))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            l10n.presetTypicalDay,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.primary,
            ),
          ),
          if (day.tasks.isEmpty) Text(emptyText, style: label),
          for (final task in day.tasks)
            Row(
              children: [
                Text(l10n.trackShort(task.track), style: label),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: QuranText(
                    fmt.ranges(task.ranges, max: 1),
                    // The far side from the label in either direction.
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.left
                        : TextAlign.right,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
