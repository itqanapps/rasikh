import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/router.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/plan_text.dart';
import '../../tour/tour_controller.dart';
import '../today_actions.dart';
import '../today_view.dart';
import 'rest_day_content.dart';
import 'task_card.dart';

/// Today's tasks, or the state that replaces them: no plan, rest day,
/// nothing planned. Done tasks collapse; put-off tracks get an undo line.
class TodayContent extends ConsumerWidget {
  const TodayContent({super.key, required this.view});

  final TodayView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = view.plan;
    if (plan == null) {
      return _StateCard(
        icon: Icons.spa_outlined,
        title: l10n.todayNoPlan,
        body: l10n.todayNoPlanBody,
        action: FilledButton(
          onPressed: () => context.push(AppRoutes.onboarding),
          child: Text(l10n.todaySetUpPlan),
        ),
      );
    }

    final actions = ref.read(todayActionsProvider);
    final restScope = view.restScope(view.today);
    final restEntry = view.dateRestOn(view.today);
    if (restScope == RestScope.all) {
      final card = _StateCard(
        icon: Icons.eco_outlined,
        title: l10n.restDayTitle,
        body: restEntry == null
            ? '${l10n.restDayBody}\n${l10n.dayRestFromPlan}'
            : l10n.restDayBody,
        action: restEntry?.scope == RestScope.all
            ? TextButton(
                onPressed: () => actions.clearRest(plan, view.today),
                child: Text(l10n.undo),
              )
            : null,
      );
      return RestDayContent(view: view, card: card);
    }

    final tasks = view.tasks;
    final left = tasks.where((t) => !t.done).length;
    final c = context.colors;
    final muted = TextStyle(fontSize: 13, color: c.muted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                l10n.todayWird,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (tasks.isNotEmpty)
              Text(
                left == 0
                    ? l10n.todayAllDoneShort
                    : l10n.todayRemaining(
                        ref.number(left),
                        ref.number(tasks.length),
                      ),
                style: TextStyle(fontSize: 12, color: c.muted),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (restScope == RestScope.newOnly) ...[
          _Banner(
            text: l10n.restNoNewBanner,
            onUndo: restEntry?.scope == RestScope.newOnly
                ? () => actions.clearRest(plan, view.today)
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final t in tasks) ...[
          if (t.done)
            DoneTaskRow(task: t)
          else
            TaskCard(
              // The app tour points at the first open task.
              key: t == tasks.firstWhere((t) => !t.done)
                  ? ref.watch(tourKeysProvider).task
                  : null,
              view: view,
              task: t.task,
            ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final s in view.skippedToday)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.skippedLine(l10n.trackName(s.track)),
                    style: muted,
                  ),
                ),
                TextButton(
                  onPressed: () => actions.unskip(s),
                  style: TextButton.styleFrom(foregroundColor: c.primary),
                  child: Text(l10n.undo),
                ),
              ],
            ),
          ),
        if (view.allDone)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              l10n.todayAllDone,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: c.muted),
            ),
          ),
        if (tasks.isEmpty && view.skippedToday.isEmpty)
          _StateCard(
            icon: Icons.wb_twilight_outlined,
            title: l10n.todayNothingPlanned,
            body: l10n.todayNothingPlannedHint,
          ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.onUndo});

  final String text;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 13, color: c.primary)),
          ),
          if (onUndo != null)
            TextButton(
              onPressed: onUndo,
              style: TextButton.styleFrom(foregroundColor: c.primary),
              child: Text(AppLocalizations.of(context).undo),
            ),
        ],
      ),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Icon(icon, size: 40, color: c.primary),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: c.muted, height: 1.7),
            ),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
