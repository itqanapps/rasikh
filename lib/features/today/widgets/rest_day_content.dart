import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/directional_chevron.dart';
import '../today_controller.dart';
import '../today_view.dart';
import 'day_rows.dart';

/// Today as a full rest day: the rest [card], then a quiet preview of the
/// next day with tasks.
class RestDayContent extends StatelessWidget {
  const RestDayContent({super.key, required this.view, required this.card});

  final TodayView view;

  /// The rest state card (title, body and undo for a one-off rest).
  final Widget card;

  @override
  Widget build(BuildContext context) {
    final next = view.nextUp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        if (next != null) ...[
          const SizedBox(height: AppSpacing.xxl),
          _NextUp(view: view, day: next),
        ],
      ],
    );
  }
}

/// The next day with tasks, dimmed and read-only. Tapping opens that day.
class _NextUp extends ConsumerWidget {
  const _NextUp({required this.view, required this.day});

  final TodayView view;
  final DayPlan day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final label = day.date == view.today.addDays(1)
        ? l10n.restTomorrow
        : ref.dateFormatter(context).short(day.date);
    return InkWell(
      onTap: () => ref.read(selectedDayProvider.notifier).select(day.date),
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.restNextUp(label),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.muted,
                    ),
                  ),
                ),
                DirectionalChevron(size: 18, color: c.muted),
              ],
            ),
          ),
          Opacity(
            opacity: 0.75,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, t) in day.tasks.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  PlannedRow(task: t),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
